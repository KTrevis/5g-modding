//! Only the Windows bootstrap calls this code, while neither UI DLL is mapped.
use super::*;

pub(super) const PENDING: &str = "tools/launcher-next.zip";
pub(super) const FILES: [&str; 5] = [
    "tools/ui/SDL3.dll",
    "tools/ui/buttons.png",
    "tools/ui/home.png",
    "tools/ui/launcher.dll",
    "tools/ui/setup.png",
];

// Only a damaged download survives activation. A failed trial DLL is never
// retried until the publisher ships a different package.
pub(super) fn pending_corrupt(root: &Path, name: &str, pkg: &Package) -> bool {
    let path = root.join(name);
    path.exists()
        && check_path(root, name).is_ok()
        && (!path.metadata().is_ok_and(|m| m.len() == pkg.size)
            || !fs::read(path).is_ok_and(|bytes| validate_package(pkg, &bytes).is_ok()))
}

#[cfg(any(windows, test))]
fn activate(root: &Path) -> Result<bool> {
    // Includes an interrupted content update or an interrupted DLL replacement.
    recover(root)?;
    recover_at(root, &root.join("tools/.trial"))?;
    for path in FILES {
        check_path(root, path)?;
    }
    check_path(root, PENDING)?;
    let pending = root.join(PENDING);
    if !pending.exists() {
        return Ok(false);
    }
    let attempt = || -> Result<()> {
        check_path(root, STATE)?;
        check_path(root, "tools/channel.json")?;
        let channel: Channel = serde_json::from_slice(&fs::read(root.join("tools/channel.json"))?)?;
        let state = verify(
            &fs::read(root.join(STATE))?,
            &hex::decode(channel.key)?,
            true,
        )?;
        let pkg = state.windows_ui.context("no signed launcher update")?;
        ensure!(pending.metadata()?.len() == pkg.size, "wrong launcher size");
        let stage = root.join("tools/.trial/new");
        stage_package(&stage, &pkg, fs::read(&pending)?)?;
        replace_files(root, &root.join("tools/.trial"), FILES)?;
        // A crash in DllMain must restore the previous launcher on restart,
        // rather than repeatedly attempting to load the same DLL.
        fs::remove_file(&pending)?;
        Ok(())
    };
    match attempt() {
        Ok(()) => Ok(true),
        Err(e) => {
            recover_at(root, &root.join("tools/.trial"))?;
            let _ = fs::write(root.join("tools/launcher.log"), format!("{e:#}"));
            Ok(false)
        }
    }
}

#[cfg(any(windows, test))]
fn finish(root: &Path, loaded: bool) -> Result<()> {
    if loaded {
        fs::remove_file(root.join("tools/.trial/journal"))?;
        let _ = fs::remove_file(root.join("tools/launcher.log"));
    } else {
        let _ = fs::write(
            root.join("tools/launcher.log"),
            "Cannot load new launcher. Restoring previous files.",
        );
    }
    recover_at(root, &root.join("tools/.trial"))
}

#[cfg(windows)]
#[no_mangle]
pub extern "C" fn kanto_launcher_activate() -> i32 {
    match std::panic::catch_unwind(|| activate(Path::new("."))) {
        Ok(Ok(changed)) => i32::from(changed),
        _ => -1,
    }
}

#[cfg(windows)]
#[no_mangle]
pub extern "C" fn kanto_launcher_finish(loaded: i32) -> i32 {
    match std::panic::catch_unwind(|| finish(Path::new("."), loaded != 0)) {
        Ok(Ok(())) => 0,
        _ => 1,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use ring::signature::{Ed25519KeyPair, KeyPair};
    use serde_json::json;
    use std::io::Write;
    use zip::write::SimpleFileOptions;

    #[test]
    fn offline_trial_recovery_and_next_release() -> Result<()> {
        let temp = tempfile::tempdir()?;
        let root = temp.path();
        let key = Ed25519KeyPair::from_seed_unchecked(&[23; 32]).unwrap();
        let public = key.public_key().as_ref();
        fs::create_dir_all(root.join("tools/ui"))?;
        fs::write(
            root.join("tools/channel.json"),
            serde_json::to_vec(&json!({
                "key":hex::encode(public), "url":"https://unused.invalid"
            }))?,
        )?;
        for file in FILES {
            fs::write(root.join(file), b"base")?;
        }

        let release = |revision, value: &[u8], files: &[&str]| -> Result<_> {
            let mut writer = zip::ZipWriter::new(Cursor::new(Vec::new()));
            for file in FILES {
                writer.start_file(file, SimpleFileOptions::default())?;
                writer.write_all(value)?;
            }
            let bytes = writer.finish()?.into_inner();
            let hash = hex::encode(digest::digest(&digest::SHA256, &bytes));
            let placeholder =
                |files: &[&str]| json!({"files":files,"sha256":"00".repeat(32),"size":1});
            let mut data = json!({
                "platform":"all","format":3,"api":7,"min_engine":1,"revision":revision,"mods":["demo"],
                "packages":{
                    "engine":placeholder(&["SDL3.dll","game.exe"]),
                    "demo":placeholder(&["mods/demo/eidos_mod.json"])
                }
            });
            data["packages"]["engine"]["engine_version"] = json!(1);
            if !files.is_empty() {
                data["windows_ui"] = json!({"files":files,"sha256":hash,"size":bytes.len()});
            }
            let sig = key.sign(&serde_json::to_vec(&data)?);
            let raw =
                serde_json::to_vec(&json!({"release":data,"signature":hex::encode(sig.as_ref())}))?;
            let windows = verify(&raw, public, true)?;
            let other = verify(&raw, public, false)?;
            assert!(other.windows_ui.is_none());
            assert!(!other.packages.contains_key("engine"));
            assert!(other.packages.contains_key("demo"));
            Ok((windows, raw, bytes))
        };
        let check = |value: &[u8]| {
            for file in FILES {
                assert_eq!(fs::read(root.join(file)).unwrap(), value);
            }
        };
        let (initial, _, _) = release(1, b"", &[])?;
        assert!(!activate(root)?);
        let mut bad = FILES;
        bad[0] = "tools/SDL3.dll";
        assert!(release(2, b"wrong", &bad).is_err());
        let (trial, raw, bytes) = release(2, b"trial", &FILES)?;
        assert!(install(
            root,
            Some(&initial),
            &trial,
            &raw,
            || {},
            |_| Ok(b"bad".to_vec())
        )
        .is_err());
        recover(root)?;
        install(
            root,
            Some(&initial),
            &trial,
            &raw,
            || {},
            |_| Ok(bytes.clone()),
        )?;
        check(b"base");
        // Neither the archive nor a tampered installed state can authorize a replacement.
        let mut invalid = raw.clone();
        let start = invalid.windows(4).position(|w| w == b"demo").unwrap();
        invalid[start] ^= 1;
        fs::write(root.join(STATE), invalid)?;
        assert!(!activate(root)?);
        fs::write(root.join(STATE), &raw)?;
        fs::write(root.join(PENDING), vec![0; bytes.len()])?;
        assert!(!activate(root)?);
        check(b"base");

        let (retry, raw, _) = release(3, b"trial", &FILES)?;
        install(
            root,
            Some(&trial),
            &retry,
            &raw,
            || {},
            |_| Ok(bytes.clone()),
        )?;
        assert!(activate(root)?);
        check(b"trial");
        finish(root, false)?;
        check(b"base");
        assert!(!activate(root)?);
        let (same, raw, _) = release(4, b"trial", &FILES)?;
        install(
            root,
            Some(&retry),
            &same,
            &raw,
            || panic!("duplicate notification"),
            |_| panic!("bad DLL retried"),
        )?;
        assert!(!activate(root)?);

        let (crash, raw, bytes) = release(5, b"crash", &FILES)?;
        install(
            root,
            Some(&same),
            &crash,
            &raw,
            || {},
            |_| Ok(bytes.clone()),
        )?;
        assert!(activate(root)?);
        check(b"crash");
        // A restart without finish() simulates a crash during initialization after a normal sync.
        recover(root)?;
        assert!(root.join("tools/.trial/journal").is_file());
        assert!(!activate(root)?);
        check(b"base");
        let (fixed, raw, bytes) = release(6, b"fixed", &FILES)?;
        install(
            root,
            Some(&crash),
            &fixed,
            &raw,
            || {},
            |_| Ok(bytes.clone()),
        )?;
        assert!(activate(root)?);
        finish(root, true)?;
        assert!(!activate(root)?);
        check(b"fixed");
        assert_eq!(fs::read(root.join(STATE))?, raw);
        Ok(())
    }
}
