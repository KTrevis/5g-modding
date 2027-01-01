//! Only the installed macOS bundle and Linux AppImage can replace themselves.
//! The application carries its own signed build revision, independent of mods.
use super::*;
use std::ffi::CString;
use std::os::unix::{
    ffi::OsStrExt,
    fs::{DirBuilderExt, PermissionsExt},
};
use std::path::PathBuf;

#[derive(Deserialize)]
pub(super) struct App {
    revision: u64,
    #[serde(flatten)]
    package: Package,
}

#[cfg(all(target_os = "linux", target_arch = "x86_64"))]
const TARGET: &str = "linux-x86_64";
#[cfg(all(target_os = "linux", target_arch = "aarch64"))]
const TARGET: &str = "linux-aarch64";
#[cfg(all(target_os = "macos", target_arch = "aarch64"))]
const TARGET: &str = "macos-arm64";
#[cfg(all(target_os = "macos", target_arch = "x86_64"))]
const TARGET: &str = "macos-x86_64";

#[cfg(target_os = "macos")]
fn installed() -> Result<PathBuf> {
    let exe = std::env::current_exe()?.canonicalize()?;
    ensure!(
        exe.ends_with("Contents/MacOS/eidos"),
        "not a packaged application"
    );
    let app = exe.ancestors().nth(3).context("missing application")?;
    ensure!(app.extension().is_some_and(|s| s == "app"), "expected .app");
    Ok(app.to_owned())
}

#[cfg(target_os = "linux")]
fn installed() -> Result<PathBuf> {
    let image = PathBuf::from(std::env::var_os("APPIMAGE").context("not running from AppImage")?);
    let mount = PathBuf::from(std::env::var_os("APPDIR").context("missing AppImage mount")?);
    ensure!(
        image.is_absolute()
            && !image.is_symlink()
            && image.is_file()
            && std::env::current_exe()?
                .canonicalize()?
                .starts_with(mount.canonicalize()?),
        "invalid AppImage location"
    );
    check_image(&image)?;
    Ok(image)
}

#[cfg(target_os = "linux")]
fn check_image(path: &Path) -> Result<()> {
    #[cfg(target_arch = "x86_64")]
    const MACHINE: u16 = 62;
    #[cfg(target_arch = "aarch64")]
    const MACHINE: u16 = 183;
    let mut header = [0; 20];
    fs::File::open(path)?.read_exact(&mut header)?;
    ensure!(
        &header[..6] == b"\x7fELF\x02\x01"
            && &header[8..11] == b"AI\x02"
            && header[18..20] == MACHINE.to_le_bytes(),
        "invalid AppImage for {TARGET}"
    );
    Ok(())
}

fn exchange(a: &Path, b: &Path) -> Result<()> {
    let a = CString::new(a.as_os_str().as_bytes())?;
    let b = CString::new(b.as_os_str().as_bytes())?;
    // Both names are on the same filesystem. Failure leaves both paths intact.
    #[cfg(target_os = "macos")]
    let status = unsafe { libc::renamex_np(a.as_ptr(), b.as_ptr(), libc::RENAME_SWAP) };
    #[cfg(target_os = "linux")]
    let status = unsafe {
        libc::renameat2(
            libc::AT_FDCWD,
            a.as_ptr(),
            libc::AT_FDCWD,
            b.as_ptr(),
            libc::RENAME_EXCHANGE,
        )
    };
    if status != 0 {
        return Err(std::io::Error::last_os_error().into());
    }
    Ok(())
}

fn previous(path: &Path) -> PathBuf {
    let mut name = std::ffi::OsString::from(".kanto-previous-");
    name.push(path.file_name().unwrap());
    path.with_file_name(name)
}

// Rotate only our own backup for this exact application. Never prune by glob.
fn activate(path: &Path, stage: &Path, entry: &str) -> Result<()> {
    let backup = previous(path);
    let marker = "kanto-backup";
    let identity = path
        .file_name()
        .context("missing application name")?
        .as_bytes();
    if backup.try_exists()? || backup.is_symlink() {
        ensure!(
            !backup.is_symlink()
                && !backup.join(marker).is_symlink()
                && fs::read(backup.join(marker))? == identity
                && !backup.join(entry).is_symlink()
                && backup.join(entry).exists()
                && fs::read_dir(&backup)?.count() == 2,
            "unexpected backup folder"
        );
    }
    fs::write(stage.join(marker), identity)?;
    exchange(path, &stage.join(entry))?;
    // The old application is now in stage. Keep it even if rotation fails.
    if backup.exists() {
        if exchange(stage, &backup).is_ok() {
            let _ = fs::remove_dir_all(stage);
        }
    } else {
        let _ = fs::rename(stage, &backup);
    }
    Ok(())
}

fn replace(path: &Path, app: &App, bytes: Vec<u8>) -> Result<()> {
    let pkg = &app.package;
    let mut seen = BTreeSet::new();
    for file in &pkg.files {
        ensure!(
            safe(file) && seen.insert(file.to_ascii_lowercase()),
            "invalid application path"
        );
    }
    #[cfg(target_os = "linux")]
    let (entry, executable) = {
        ensure!(pkg.files == ["Kanto.AppImage"], "expected one AppImage");
        ("Kanto.AppImage", "Kanto.AppImage")
    };
    #[cfg(target_os = "macos")]
    let (entry, executable) = {
        ensure!(
            pkg.files
                .iter()
                .all(|f| f.starts_with("Eidos.app/Contents/"))
                && seen.contains("eidos.app/contents/macos/eidos")
                && seen.contains("eidos.app/contents/info.plist"),
            "invalid macOS bundle"
        );
        ("Eidos.app", "Eidos.app/Contents/MacOS/eidos")
    };
    let parent = path.parent().context("missing application folder")?;
    let stage = parent.join(format!(
        ".kanto-previous-{}-{}",
        app.revision,
        std::process::id()
    ));
    fs::DirBuilder::new().mode(0o700).create(&stage)?;
    let result = (|| {
        stage_package(&stage, pkg, bytes)?;
        let new = stage.join(entry);
        fs::set_permissions(stage.join(executable), fs::Permissions::from_mode(0o755))?;
        #[cfg(target_os = "macos")]
        {
            for file in &pkg.files {
                if file.ends_with(".dylib") {
                    fs::set_permissions(stage.join(file), fs::Permissions::from_mode(0o755))?;
                }
            }
            ensure!(
                std::process::Command::new("/usr/bin/codesign")
                    .args(["--verify", "--deep", "--strict"])
                    .arg(&new)
                    .status()?
                    .success(),
                "invalid macOS code signature"
            );
        }
        #[cfg(target_os = "linux")]
        check_image(&new)?;
        activate(path, &stage, entry)
    })();
    if result.is_err() {
        let _ = fs::remove_dir_all(&stage);
    }
    result
}

pub(super) fn refresh(
    root: &Path,
    channel: &Channel,
    data: &Release,
    baseline: u64,
    updating: &dyn Fn(),
) -> Result<bool> {
    let Some(app) = data.desktop.get(TARGET) else {
        return Ok(false);
    };
    if app.revision <= baseline {
        return Ok(false);
    }
    let log = root.join("tools/desktop-update.log");
    let attempt = || -> Result<()> {
        let pkg = &app.package;
        ensure!(
            app.revision <= data.revision
                && (1..=LIMIT).contains(&pkg.size)
                && hex::decode(&pkg.sha256)?.len() == 32,
            "invalid desktop release"
        );
        let path = installed()?;
        updating();
        let url = format!("{}/{}.zip", channel.url.trim_end_matches('/'), pkg.sha256);
        let agent = ureq::AgentBuilder::new().redirects(0).build();
        let bytes = get(&agent, &url, pkg.size, 30 + pkg.size / 50_000)?;
        replace(&path, app, bytes)
    };
    match attempt() {
        Ok(()) => {
            let _ = fs::remove_file(log);
            Ok(true)
        }
        Err(err) => {
            let _ = fs::write(log, format!("{err:#}"));
            Err(err)
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn exchange_preserves_previous_app_and_survives_failure() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let installed = tmp.path().join("installed");
        let staged = tmp.path().join("staged");
        fs::write(&installed, b"old")?;
        assert!(exchange(&installed, &staged).is_err());
        assert_eq!(fs::read(&installed)?, b"old");
        fs::write(&staged, b"new")?;
        exchange(&installed, &staged)?;
        assert_eq!(fs::read(&installed)?, b"new");
        assert_eq!(fs::read(&staged)?, b"old");
        Ok(())
    }

    #[test]
    fn keeps_only_previous_version_and_preserves_unrelated_files() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let path = tmp.path().join("My game");
        let stage = tmp.path().join("stage");
        let backup = previous(&path);
        fs::write(&path, [1])?;
        for version in 2u8..=3 {
            fs::create_dir(&stage)?;
            fs::write(stage.join("game"), [version])?;
            activate(&path, &stage, "game")?;
            assert_eq!(fs::read(&path)?, [version]);
            assert_eq!(fs::read(backup.join("game"))?, [version - 1]);
            assert!(!stage.exists());
        }
        fs::write(backup.join("personal"), "keep")?;
        fs::create_dir(&stage)?;
        fs::write(stage.join("game"), [4])?;
        assert!(activate(&path, &stage, "game").is_err());
        assert_eq!(fs::read(&path)?, [3]);
        assert_eq!(fs::read(backup.join("personal"))?, b"keep");
        Ok(())
    }

    #[cfg(target_os = "linux")]
    #[test]
    fn only_accept_native_appimages() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let image = tmp.path().join("Kanto.AppImage");
        let mut header = *b"\x7fELF\x02\x01\x01\0AI\x02\0\0\0\0\0\x03\0\0\0";
        for (machine, arch) in [(62, "x86_64"), (183, "aarch64"), (40, "arm")] {
            header[18] = machine;
            fs::write(&image, header)?;
            assert_eq!(check_image(&image).is_ok(), arch == std::env::consts::ARCH);
        }
        assert_eq!(TARGET, format!("linux-{}", std::env::consts::ARCH));
        Ok(())
    }

    #[test]
    fn invalid_download_never_replaces_app() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let path = tmp.path().join("installed");
        fs::write(&path, b"old")?;
        let mut app = App {
            revision: 3,
            package: Package {
                engine_version: None,
                sha256: "00".repeat(32),
                size: 3,
                files: vec!["../installed".into()],
            },
        };
        assert!(replace(&path, &app, vec![1, 2, 3]).is_err());
        #[cfg(target_os = "linux")]
        let files = ["Kanto.AppImage"];
        #[cfg(target_os = "macos")]
        let files = [
            "Eidos.app/Contents/MacOS/eidos",
            "Eidos.app/Contents/Info.plist",
        ];
        app.package.files = files.into_iter().map(String::from).collect();
        let err = replace(&path, &app, vec![1, 2, 3]).unwrap_err();
        assert!(err.to_string().contains("hash mismatch"));
        assert_eq!(fs::read(&path)?, b"old");
        assert_eq!(fs::read_dir(tmp.path())?.count(), 1);
        Ok(())
    }

    // Exercise the real signed artifact without replacing the running test executable.
    #[test]
    #[ignore = "requires a local channel and its signed desktop release in KANTO_TEST_RELEASE"]
    fn packaged_application() -> Result<()> {
        let dir = PathBuf::from(std::env::var("KANTO_TEST_RELEASE")?);
        let channel: Channel = serde_json::from_slice(&fs::read(dir.join("channel.json"))?)?;
        let public = dir.join("public");
        let release = verify(
            &fs::read(public.join("manifest.json"))?,
            &hex::decode(channel.key)?,
            false,
        )?;
        let app = &release.desktop[TARGET];
        let tmp = tempfile::tempdir()?;
        #[cfg(target_os = "macos")]
        let (entry, executable) = ("Eidos.app", "Eidos.app/Contents/MacOS/eidos");
        #[cfg(target_os = "linux")]
        let (entry, executable) = ("Kanto.AppImage", "Kanto.AppImage");
        let path = tmp.path().join(entry);
        #[cfg(target_os = "macos")]
        fs::create_dir(&path)?;
        #[cfg(target_os = "linux")]
        fs::write(&path, b"old")?;
        replace(
            &path,
            app,
            fs::read(public.join(format!("{}.zip", app.package.sha256)))?,
        )?;
        assert!(previous(&path).join(entry).exists());
        assert_ne!(
            fs::metadata(tmp.path().join(executable))?
                .permissions()
                .mode()
                & 0o111,
            0
        );
        Ok(())
    }
}
