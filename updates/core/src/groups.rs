//! Reuse the local import's source IDs and binary deltas. Only programs
//! and expected digests travel over the content channel.
use super::*;
use generators::{entry, execute, hash, read, Cache, LAYER, MAX};
use library::Group;

#[derive(Deserialize)]
struct Recipe {
    sources: BTreeMap<String, Vec<usize>>,
    files: BTreeMap<String, (String, usize, usize, String)>,
}
#[derive(Deserialize)]
struct Source {
    path: String,
    sha256: String,
}

pub(super) fn casino(name: &str) -> bool {
    matches!(
        name,
        "slot_panel.lua" | "slot_painter.lua" | "slot_tiles.lua"
    )
}

fn destination(name: &str) -> String {
    if casino(name) {
        format!("mods/kanto/generated/{name}")
    } else {
        format!("{LAYER}/{name}")
    }
}

fn local(zip: &mut ZipArchive<Cursor<Vec<u8>>>, name: &str) -> Result<Vec<u8>> {
    let mut bytes = Vec::new();
    zip.by_name(name)?
        .take(MAX as u64 + 1)
        .read_to_end(&mut bytes)?;
    ensure!(bytes.len() <= MAX, "oversize local recipe");
    Ok(bytes)
}

pub(super) fn prepare(
    root: &Path,
    stage: &Path,
    zip: &mut ZipArchive<Cursor<Vec<u8>>>,
    old: &Cache,
    next: &mut Cache,
    changes: &mut Vec<String>,
) -> Result<()> {
    let modules: BTreeMap<String, String> = serde_json::from_slice(&entry(zip, "groups.json")?)?;
    let overrides: BTreeMap<String, Option<String>> =
        serde_json::from_slice(&entry(zip, "outputs.json")?)?;
    let mut programs = BTreeMap::new();
    for (group, name) in modules {
        let code = entry(zip, &format!("{name}.wasm"))?;
        programs.insert(group, (hash(&code), code));
    }
    #[cfg(feature = "onboarding")]
    let (base, library) = (
        onboarding::conversion_recipe()?,
        onboarding::library_recipe()?,
    );
    #[cfg(not(feature = "onboarding"))]
    let (base, library) = (
        read(root, "tools/recipe.zip")?,
        read(root, "tools/hgss.zip")?,
    );
    let mut base = ZipArchive::new(Cursor::new(base))?;
    let mut lib = ZipArchive::new(Cursor::new(library))?;
    let sources: Vec<Source> = serde_json::from_slice(&local(&mut base, "files.json")?)?;
    let recipe: Recipe = serde_json::from_slice(&local(&mut base, "index.json")?)?;
    let groups: Vec<Group> = serde_json::from_slice(&local(&mut lib, "library.json")?)?;
    let mut pending = Vec::new();
    for (kind, ids) in &recipe.sources {
        let mut inputs = Vec::new();
        for id in ids {
            let item = sources.get(*id).context("unknown archive")?;
            inputs.push((item.path.clone(), item.sha256.clone()));
        }
        let files = |family: &str| {
            recipe
                .files
                .iter()
                .filter(|(_, r)| r.0 == family)
                .map(|(name, (_, start, len, digest))| (name.clone(), *start, *len, digest.clone()))
                .collect()
        };
        if kind == "sound" {
            pending.push((
                "sdat".to_owned(),
                Group {
                    inputs: inputs.clone(),
                    blob: None,
                    files: files("sdat"),
                },
                true,
            ));
        }
        pending.push((
            kind.clone(),
            Group {
                inputs,
                blob: Some(kind.clone()),
                files: files(kind),
            },
            true,
        ));
    }
    for g in groups {
        let first = &g.files.first().context("empty group")?.0;
        let kind = if g.inputs.is_empty() {
            "metadata"
        } else if first.starts_with("wb_sound_data.sdat/") {
            "audio"
        } else if first.starts_with("hgss/3d/") {
            "models"
        } else {
            "sprites"
        };
        pending.push((kind.to_owned(), g, false));
    }
    let mut remaining: BTreeSet<_> = overrides.keys().collect();
    let mut budget = LIMIT as usize;
    for (i, (kind, group, import)) in pending.into_iter().enumerate() {
        let (digest, code) = programs.get(&kind).context("missing conversion program")?;
        let marker = format!("@{kind}-{i}");
        let mut identity = digest::Context::new(&digest::SHA256);
        identity.update(digest.as_bytes());
        identity.update(&serde_json::to_vec(&(&group.inputs, &group.files))?);
        let mut changed = Vec::new();
        for (name, _, _, original) in &group.files {
            if let Some(expected) = overrides.get(name) {
                ensure!(
                    (generators::asset(name) || casino(name)) && remaining.remove(name),
                    "unsafe or duplicate override"
                );
                identity.update(&serde_json::to_vec(&(name, expected))?);
                ensure!(
                    !casino(name) || expected.is_some(),
                    "Lua output must be pinned"
                );
                changed.push((name, expected.as_ref()));
            } else if casino(name) {
                changed.push((name, Some(original)));
            }
        }
        // The native importer has already verified the unchanged files.
        // Only run a conversion when the active recipe needs its output.
        if changed.is_empty() {
            continue;
        }
        let key = hex::encode(identity.finish());
        if old.get(&marker).is_some_and(|(k, _)| *k == key)
            && changed.iter().all(|(name, h)| {
                old.get(*name).is_some_and(|(k, d)| {
                    *k == key
                        && h.is_none_or(|expected| expected == d)
                        && read(root, &destination(name)).is_ok_and(|b| hash(&b) == *d)
                })
            })
        {
            for (name, _) in changed {
                next.insert(name.clone(), old[name].clone());
            }
            next.insert(marker, (key, String::new()));
            continue;
        }
        let mut input = vec![0; 4];
        for (path, expected) in &group.inputs {
            let raw = read(root, &format!("heartgold/ipkj-v1/{path}"))?;
            ensure!(
                hash(&raw) == *expected && input.len() + raw.len() < MAX,
                "bad source {path}"
            );
            input.extend(raw);
        }
        let delta = match group.blob {
            Some(name) => local(if import { &mut base } else { &mut lib }, &name)?,
            None => Vec::new(),
        };
        let patch = !group.inputs.is_empty() && !delta.is_empty();
        if group.inputs.is_empty() {
            input.extend(&delta);
        }
        let len = input.len() - 4;
        input[..4].copy_from_slice(&(len as u32).to_le_bytes());
        input.resize(input.len().next_multiple_of(4), 0);
        let limit = if patch {
            ensure!(delta.len() >= 8, "short delta");
            input.extend((delta.len() as u32).to_le_bytes());
            input.extend(&delta);
            input.resize(input.len().next_multiple_of(4), 0);
            (delta.len() - 8)
                .checked_sub(models::number(&delta))
                .context("invalid delta")?
        } else {
            input.extend([0; 4]);
            len
        };
        let data = execute(code, &input, limit).with_context(|| format!("conversion {kind}"))?;
        for (name, start, size, expected) in group.files {
            let bytes = data
                .get(start..)
                .and_then(|b| b.get(..size))
                .context("invalid output range")?;
            let h = hash(bytes);
            let pin = overrides.get(&name).map_or(Some(&expected), Option::as_ref);
            ensure!(pin.is_none_or(|v| *v == h), "conversion mismatch {name}");
            // Unmodified results already exist in the verified offline layer.
            if overrides.contains_key(&name) || casino(&name) {
                budget = budget.checked_sub(size).context("oversize output")?;
                let dest = destination(&name);
                check_path(root, &dest)?;
                let file = disk(stage, &dest);
                fs::create_dir_all(file.parent().unwrap())?;
                fs::write(file, bytes)?;
                next.insert(name, (key.clone(), h));
                changes.push(dest);
            }
        }
        next.insert(marker, (key, String::new()));
    }
    ensure!(remaining.is_empty(), "unknown conversion output");
    Ok(())
}
