//! The same source-dependent recipe runs on Windows and native clients.
use super::*;

const CACHE: &str = "heartgold/ipkj-v1";
pub(super) const LAYER: &str = "heartgold/ipkj-v1/HGSS";

#[derive(Deserialize)]
pub(super) struct Group {
    pub(super) inputs: Vec<(String, String)>,
    pub(super) blob: Option<String>,
    pub(super) files: Vec<(String, usize, usize, String)>,
}

fn hash(data: &[u8]) -> String {
    hex::encode(digest::digest(&digest::SHA256, data))
}

fn read(zip: &mut ZipArchive<Cursor<&[u8]>>, name: &str) -> Result<Vec<u8>> {
    let mut bytes = Vec::new();
    zip.by_name(name)?.read_to_end(&mut bytes)?;
    Ok(bytes)
}

pub(super) fn prepare(root: &Path) -> Result<()> {
    check_path(root, LAYER)?;
    ensure!(
        root.join(CACHE).join("files.json").is_file(),
        "missing HeartGold import"
    );
    #[cfg(feature = "onboarding")]
    let bytes = onboarding::library_recipe()?;
    #[cfg(not(feature = "onboarding"))]
    let bytes = {
        check_path(root, "tools/hgss.zip")?;
        fs::read(root.join("tools/hgss.zip"))?
    };
    install(root, &bytes)
}

fn install(root: &Path, bytes: &[u8]) -> Result<()> {
    let mut zip = ZipArchive::new(Cursor::new(bytes))?;
    let index = read(&mut zip, "library.json")?;
    let id = hash(&index);
    let groups: Vec<Group> = serde_json::from_slice(&index)?;
    let dest = root.join(LAYER);
    let marker = dest.join(".complete");
    if fs::read_to_string(&marker).ok().as_ref() == Some(&id)
        && groups
            .iter()
            .flat_map(|g| &g.files)
            .all(|(name, _, len, _)| {
                dest.join(name)
                    .symlink_metadata()
                    .is_ok_and(|m| m.is_file() && m.len() == *len as u64)
            })
    {
        return Ok(());
    }

    // Only the generated directory is disposable. Never write into the raw archives.
    let stage = root.join(CACHE).join("HGSS-new");
    check_path(root, "heartgold/ipkj-v1/HGSS-new")?;
    if stage.exists() {
        fs::remove_dir_all(&stage)?;
    }
    fs::create_dir_all(&stage)?;
    for group in groups {
        let mut source = Vec::new();
        for (path, expected) in group.inputs {
            check_path(root, &format!("{CACHE}/{path}"))?;
            let data = fs::read(root.join(CACHE).join(&path))?;
            ensure!(hash(&data) == expected, "damaged HeartGold archive {path}");
            source.extend_from_slice(&data);
        }
        let data = match group.blob {
            None => source,
            Some(name) if source.is_empty() => read(&mut zip, &name)?,
            Some(name) => models::patch(&source, &read(&mut zip, &name)?)?,
        };
        for (name, start, size, expected) in group.files {
            ensure!(
                safe(&name)
                    && (name.starts_with("hgss/") || name.starts_with("wb_sound_data.sdat/")),
                "invalid library path {name}"
            );
            let part = data
                .get(start..start.checked_add(size).context("invalid span")?)
                .context("invalid HGSS range")?;
            ensure!(hash(part) == expected, "invalid HGSS conversion {name}");
            let path = stage.join(name);
            fs::create_dir_all(path.parent().unwrap())?;
            fs::write(path, part)?;
        }
    }
    fs::write(stage.join(".complete"), id)?;
    if dest.exists() {
        fs::remove_dir_all(&dest)?;
    }
    fs::rename(stage, dest)?;
    Ok(())
}
