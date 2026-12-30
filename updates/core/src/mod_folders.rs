//! Signed ZIP members retain their original names for older clients.
//! Only the installation root changes. Never publish paths from personal mods.
use super::*;
use std::path::PathBuf;

pub(super) const MARKER: &str = "tools/private-mods-v1";

pub(super) fn disk(root: &Path, path: &str) -> PathBuf {
    if let Some(rel) = path.strip_prefix("mods/") {
        root.join(".mods").join(rel)
    } else {
        root.join(path)
    }
}

pub(super) fn prepare(root: &Path, channel: &Channel, native: bool) -> Result<()> {
    let marker = root.join(MARKER);
    check_path(root, MARKER)?;
    ensure!(
        !root.join(".mods").is_symlink(),
        "linked official mod folder"
    );
    fs::create_dir_all(root.join(".mods"))?;
    if marker.is_file() {
        return Ok(());
    }
    // A previous launch may have moved only some files. Resume without
    // replacing new imports or moving unlisted files from a shared folder.
    if root.join(STATE).is_file() {
        let mut parents = BTreeSet::new();
        let old = verify(
            &fs::read(root.join(STATE))?,
            &hex::decode(&channel.key)?,
            native,
        )?;
        for pkg in old
            .packages
            .values()
            .chain(&old.maps)
            .chain(&old.windows_assets)
        {
            for path in &pkg.files {
                if !path.starts_with("mods/") {
                    continue;
                }
                let source = root.join(path);
                if !source.is_file() {
                    continue;
                }
                check_components(root, path)?;
                check_path(root, path)?;
                let dest = disk(root, path);
                if !dest.exists() {
                    fs::create_dir_all(dest.parent().unwrap())?;
                    fs::rename(&source, dest)?;
                    parents.insert(source.parent().unwrap().to_owned());
                }
            }
        }
        // ROM import runs before sync. Only retire identical converted copies,
        // never assume ownership of other files under the old Kanto folder.
        if old.packages.contains_key("kanto") {
            for path in imported(root)? {
                let source = root.join(&path);
                if !safe(&path)
                    || check_components(root, &path).is_err()
                    || check_path(root, &path).is_err()
                    || !source.is_file()
                {
                    continue;
                }
                if let (Ok(a), Ok(b)) = (fs::read(&source), fs::read(disk(root, &path))) {
                    if a == b && fs::remove_file(&source).is_ok() {
                        parents.insert(source.parent().unwrap().to_owned());
                    }
                }
            }
        }
        let personal = root.join("mods");
        for parent in parents.into_iter().rev() {
            for dir in parent.ancestors() {
                if dir == personal || fs::remove_dir(dir).is_err() {
                    break;
                }
            }
        }
    }
    fs::write(marker, b"1")?;
    Ok(())
}

#[derive(Deserialize)]
struct Personal {
    id: String,
    #[serde(default)]
    dependencies: Vec<String>,
    api: Option<u32>,
}

fn candidate(path: &Path) -> Result<Personal> {
    let manifest = path.join("eidos_mod.json");
    ensure!(
        !manifest.is_symlink() && manifest.metadata()?.len() <= 256 * 1024,
        "invalid manifest"
    );
    let info: Personal = serde_json::from_slice(&fs::read(manifest)?)?;
    ensure!(
        !info.id.is_empty()
            && info
                .id
                .bytes()
                .all(|c| c.is_ascii_alphanumeric() || b"_-.".contains(&c)),
        "invalid mod id"
    );
    ensure!(info.api.is_none_or(|api| api <= 7), "unsupported mod API");
    Ok(info)
}

fn discover(
    root: &Path,
    release: &Release,
    paths: &mut Vec<String>,
    log: &mut Vec<String>,
) -> Result<()> {
    let folder = root.join("mods");
    ensure!(!folder.is_symlink(), "linked personal mod directory");
    fs::create_dir_all(&folder)?;
    let mut active: BTreeSet<_> = release
        .mods
        .iter()
        .map(|name| name.to_ascii_lowercase())
        .collect();
    let mut reserved = active.clone();
    let mut pending = Vec::new();
    let mut entries: Vec<_> = fs::read_dir(folder)?
        .filter_map(Result::ok)
        .map(|e| e.path())
        .collect();
    entries.sort();
    for dir in entries {
        let Some(name) = dir.file_name().and_then(|n| n.to_str()) else {
            continue;
        };
        if name.starts_with('.')
            || dir.is_symlink()
            || !dir.is_dir()
            || !dir.join("eidos_mod.json").exists()
        {
            continue;
        }
        let Some(path) = dir.to_str() else { continue };
        let info = match candidate(&dir) {
            Ok(info) => info,
            Err(e) => {
                log.push(format!("{name}: {e}"));
                continue;
            }
        };
        let id = info.id.to_ascii_lowercase();
        if path.contains(';')
            || path.trim() != path
            || path.len() >= 1024
            || reserved.contains(&name.to_ascii_lowercase())
            || reserved.contains(&id)
        {
            log.push(format!("{name}: conflicting mod or invalid path"));
            continue;
        }
        reserved.insert(id.clone());
        reserved.insert(name.to_ascii_lowercase());
        pending.push((path.to_owned(), id, info.dependencies));
    }
    let mut bytes: usize = paths.iter().map(|p| p.len() + 1).sum();
    while let Some(index) = pending.iter().position(|(_, _, deps)| {
        deps.iter()
            .all(|d| active.contains(&d.to_ascii_lowercase()))
    }) {
        let (path, id, _) = pending.remove(index);
        // Engine mod slots, VFS roots, and the portable Windows argument buffer.
        if active.len() >= 32 || paths.len() >= 256 || bytes + path.len() + 1 > 16384 {
            log.push(format!("{id}: launcher capacity reached"));
            continue;
        }
        bytes += path.len() + 1;
        active.insert(id);
        paths.push(path);
    }
    for (_, id, _) in pending {
        log.push(format!("{id}: missing or cyclic dependencies"));
    }
    Ok(())
}

pub(super) fn append(root: &Path, release: &Release, paths: &mut Vec<String>) {
    let mut log = Vec::new();
    if let Err(e) = discover(root, release, paths, &mut log) {
        log.push(e.to_string());
    }
    let file = root.join("tools/personal-mods.log");
    if log.is_empty() {
        let _ = fs::remove_file(file);
    } else if !file.is_symlink() {
        let _ = fs::write(file, log.join("\n"));
    }
}
