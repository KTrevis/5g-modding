//! Only enabled Kanto profiles use the Japanese HeartGold converter.
use sha2::{Digest, Sha256};
use std::collections::HashMap;
use std::fs;
use std::io::{self, Write};
use std::path::{Path, PathBuf};
use std::process::Command;
use std::sync::Mutex;

static IMPORT: Mutex<()> = Mutex::new(());
const FILES: &str = concat!(
    include_str!("heartgold.sha256"),
    include_str!("../../../../assets/heartgold/packs.sha256")
);

fn entries() -> impl Iterator<Item = (&'static str, &'static str)> {
    FILES.lines().map(|line| line.split_once("  ").unwrap())
}

fn valid(root: &Path) -> bool {
    entries().all(|(hash, name)| {
        fs::read(root.join(name)).is_ok_and(|data| format!("{:x}", Sha256::digest(data)) == hash)
    })
}

fn matches_legacy(path: &Path, hash: &str) -> bool {
    !path.is_symlink()
        && fs::read(path).is_ok_and(|data| format!("{:x}", Sha256::digest(data)) == hash)
}

type Pending<'a> = Vec<(&'static str, Option<&'a str>)>;

fn pending<'a>(root: &Path, legacy: &'a str) -> Pending<'a> {
    let hashes: HashMap<_, _> = legacy
        .lines()
        .filter_map(|line| {
            let (hash, path) = line.split_once("  ")?;
            Some((path.strip_prefix("mods/kanto/")?, hash))
        })
        .collect();
    entries()
        .filter_map(|(_, name)| {
            let path = root.join(name);
            if !path.is_file() {
                return Some((name, None));
            }
            let hash = *hashes.get(name)?;
            matches_legacy(&path, hash).then_some((name, Some(hash)))
        })
        .collect()
}

/// Remove the pictures that earlier versions drew over trainers of Black.
fn clean(root: &Path, obsolete: &str) -> io::Result<()> {
    for (hash, name) in obsolete.lines().filter_map(|line| line.split_once("  ")) {
        let path = root.join(name);
        if matches_legacy(&path, hash) {
            fs::remove_file(path)?;
        }
    }
    Ok(())
}

fn install(cache: &Path, root: &Path, files: Pending<'_>) -> io::Result<()> {
    for (name, legacy) in files {
        let path = root.join(name);
        let parent = path.parent().unwrap();
        for dir in parent.ancestors().take_while(|p| *p != root) {
            if dir.is_symlink() {
                return Err(io::Error::other(format!(
                    "Linked mod directory: {}",
                    dir.display()
                )));
            }
        }
        fs::create_dir_all(parent)?;
        let mut file = tempfile::NamedTempFile::new_in(parent)?;
        file.write_all(&fs::read(cache.join(name))?)?;
        if let Some(hash) = legacy {
            // Conversion can take a while. Check again before replacing an old copy.
            if matches_legacy(&path, hash) {
                file.persist(path)?;
            }
        } else {
            file.persist_noclobber(path)?;
        }
    }
    Ok(())
}

fn convert(rom: &Path, cache: &Path, black: &Path) -> Result<(), String> {
    let executable = std::env::current_exe().map_err(|e| e.to_string())?;
    // Cargo puts test executables in deps/, one level below Tauri's sidecars.
    #[cfg(test)]
    let executable = executable.parent().unwrap().to_path_buf();
    let helper = executable.with_file_name(format!("heartgold{}", std::env::consts::EXE_SUFFIX));
    let parent = cache.parent().unwrap();
    fs::create_dir_all(parent).map_err(|e| e.to_string())?;
    let stage = tempfile::tempdir_in(parent).map_err(|e| e.to_string())?;
    let mut cmd = Command::new(helper);
    #[cfg(windows)]
    {
        use std::os::windows::process::CommandExt;
        cmd.creation_flags(0x08000000); // CREATE_NO_WINDOW
    }
    let output = cmd
        .arg(rom)
        .arg(stage.path())
        .arg(black)
        .arg(executable.with_file_name(format!("kenon-map{}", std::env::consts::EXE_SUFFIX)))
        .output()
        .map_err(|e| format!("Could not start the HeartGold converter: {e}"))?;
    if output.status.code() == Some(2) {
        return Err("Import failed. Select an unmodified Japanese HeartGold ROM (IPKJ).".into());
    }
    if !output.status.success() {
        return Err(format!(
            "HeartGold conversion failed: {}",
            String::from_utf8_lossy(&output.stderr)
        ));
    }
    if !valid(stage.path()) {
        return Err("HeartGold output verification failed.".into());
    }
    if cache.exists() {
        fs::remove_dir_all(cache).map_err(|e| e.to_string())?;
    }
    fs::rename(stage.path(), cache).map_err(|e| e.to_string())
}

pub fn prepare(
    profile: &Path,
    cache: &Path,
    black: &Path,
    pick: impl FnOnce() -> Option<PathBuf>,
) -> Result<(), String> {
    let mods = profile.join("mods");
    if !mods.is_dir() {
        return Ok(());
    }
    let _guard = IMPORT.lock().map_err(|e| e.to_string())?;
    let mut targets = Vec::new();
    for entry in fs::read_dir(mods).map_err(|e| e.to_string())? {
        let root = entry.map_err(|e| e.to_string())?.path();
        let kanto = match fs::read(root.join("eidos_mod.json")) {
            Ok(bytes) => serde_json::from_slice::<serde_json::Value>(&bytes)
                .is_ok_and(|manifest| manifest["id"] == "kanto"),
            Err(_) => {
                fs::read_to_string(root.join(eidos_mod::manifest::MANIFEST)).is_ok_and(|text| {
                    eidos_mod::manifest::Manifest::parse(&text, "").name == "Kanto"
                        && root.join("wb_sound_data.sdat/sdat.txt").is_file()
                })
            }
        };
        if kanto {
            if !root.is_symlink() {
                clean(
                    &root,
                    include_str!("../../../../assets/heartgold/obsolete.sha256"),
                )
                .map_err(|e| format!("Could not remove old Kanto resources: {e}"))?;
            }
            let files = pending(
                &root,
                include_str!("../../../../assets/heartgold/legacy.sha256"),
            );
            if files.is_empty() {
                continue;
            }
            if root.is_symlink() {
                return Err("Install Kanto in the profile before importing HeartGold.".into());
            }
            targets.push((root, files));
        }
    }
    if targets.is_empty() {
        return Ok(());
    }
    if !valid(cache) {
        let path = pick().ok_or("HeartGold import cancelled. Kanto was not started.")?;
        convert(&path, cache, black)?;
    }
    for (root, files) in targets {
        install(cache, &root, files)
            .map_err(|e| format!("Could not install Kanto resources: {e}"))?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn kanto(root: &Path) -> PathBuf {
        let path = root.join("mods/renamed");
        fs::create_dir_all(&path).unwrap();
        fs::write(path.join("eidos_mod.json"), r#"{"id":"kanto"}"#).unwrap();
        path
    }

    #[test]
    fn migrate_only_matching_files_in_complete_profile() {
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path().join("mod");
        let cache = dir.path().join("cache");
        fs::create_dir(&cache).unwrap();
        for (_, name) in entries() {
            let path = root.join(name);
            fs::create_dir_all(path.parent().unwrap()).unwrap();
            fs::write(path, "old").unwrap();
        }
        let legacy = format!("{:x}  mods/kanto/slot_panel.lua", Sha256::digest(b"old"));
        fs::write(cache.join("slot_panel.lua"), "new").unwrap();
        let panel = root.join("slot_panel.lua");
        let files = pending(&root, &legacy);
        assert_eq!(files.len(), 1);
        fs::write(&panel, "custom").unwrap();
        install(&cache, &root, files).unwrap();
        assert_eq!(fs::read(&panel).unwrap(), b"custom");
        fs::write(&panel, "old").unwrap();
        install(&cache, &root, pending(&root, &legacy)).unwrap();
        assert_eq!(fs::read(panel).unwrap(), b"new");
        assert!(pending(&root, &legacy).is_empty());
    }

    #[test]
    fn clean_only_unchanged_old_pictures() {
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path();
        fs::write(root.join("old"), "shipped").unwrap();
        fs::write(root.join("edited"), "custom").unwrap();
        let hash = format!("{:x}", Sha256::digest(b"shipped"));
        clean(root, &format!("{hash}  old\n{hash}  edited\n{hash}  absent")).unwrap();
        assert!(!root.join("old").exists());
        assert_eq!(fs::read(root.join("edited")).unwrap(), b"custom");
    }

    #[test]
    fn disabled_and_unrelated_mods_never_prompt() {
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path();
        let folder = kanto(root);
        fs::rename(folder, root.join("mods-disabled")).unwrap();
        fs::create_dir(root.join("mods/other")).unwrap();
        fs::write(root.join("mods/other/eidos_mod.json"), r#"{"id":"other"}"#).unwrap();
        prepare(root, &root.join("cache"), root, || panic!()).unwrap();
    }

    #[test]
    fn cancelling_or_invalid_rom_stops_before_install() {
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path();
        let folder = kanto(root);
        let cache = root.join("cache");
        assert!(prepare(root, &cache, root, || None)
            .unwrap_err()
            .contains("cancelled"));
        let wrong = folder.join("eidos_mod.json");
        assert!(prepare(root, &cache, root, || Some(wrong))
            .unwrap_err()
            .contains("Import failed"));
        assert!(!cache.exists());
        assert_eq!(fs::read_dir(folder).unwrap().count(), 1);
    }

    #[test]
    #[ignore = "requires HEARTGOLD_JP and DATA pointing to Black or White"]
    fn first_launch_and_repair() {
        let black = PathBuf::from(std::env::var_os("DATA").unwrap());
        let dir = tempfile::tempdir().unwrap();
        let root = dir.path();
        let cache = root.join("cache");
        let folder = kanto(root);
        prepare(root, &cache, &black, || {
            std::env::var_os("HEARTGOLD_JP").map(PathBuf::from)
        })
        .unwrap();
        assert!(valid(&folder));
        let other = root.join("second");
        let second = kanto(&other);
        prepare(&other, &cache, &black, || panic!()).unwrap();
        assert!(valid(&second));
        fs::write(folder.join("slot_panel.lua"), "custom").unwrap();
        fs::remove_file(folder.join("slot_tiles.lua")).unwrap();
        prepare(root, &cache, &black, || panic!()).unwrap();
        assert_eq!(
            fs::read_to_string(folder.join("slot_panel.lua")).unwrap(),
            "custom"
        );
        assert!(folder.join("slot_tiles.lua").is_file());
        fs::remove_dir_all(&cache).unwrap();
        prepare(root, &cache, &black, || panic!()).unwrap();
    }
}
