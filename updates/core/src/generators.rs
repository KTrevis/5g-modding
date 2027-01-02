//! Signed, offline, deterministic asset jobs. The only WASM ABI is linear memory.
use super::*;
use wasmi::{Config, Engine, Linker, Module, Store, StoreLimitsBuilder};

const PREFIX: &str = "mods/kanto/generators/";
pub(super) const LAYER: &str = "tools/generated";
const INDEX: &str = "tools/generation.json";
pub(super) const MAX: usize = 64 << 20;
pub(super) type Cache = BTreeMap<String, (String, String)>;

#[derive(Deserialize)]
struct Job {
    module: String,
    inputs: Vec<String>,
    output: String,
    limit: usize,
    sha256: Option<String>,
}

pub(super) fn hash(data: &[u8]) -> String {
    hex::encode(digest::digest(&digest::SHA256, data))
}

pub(super) fn execute(code: &[u8], input: &[u8], limit: usize) -> Result<Vec<u8>> {
    let mut config = Config::default();
    config.consume_fuel(true);
    let engine = Engine::new(&config);
    ensure!(code.len() <= 1 << 20, "oversize generator");
    let module = Module::new(&engine, code)?;
    let limits = StoreLimitsBuilder::new()
        .memory_size(MAX)
        .memories(1)
        .tables(1)
        .table_elements(1024)
        .build();
    let mut store = Store::new(&engine, limits);
    store.limiter(|s| s);
    store.set_fuel(500_000_000)?;
    let instance = Linker::new(&engine)
        .instantiate(&mut store, &module)?
        .ensure_no_start(&mut store)?;
    let memory = instance
        .get_memory(&store, "memory")
        .context("missing memory")?;
    let start = instance
        .get_global(&store, "__heap_base")
        .and_then(|g| g.get(&store).i32())
        .context("missing heap")? as u32 as usize;
    ensure!(
        start < MAX && input.len() < MAX && limit <= MAX && start + input.len() + limit <= MAX,
        "generator too large"
    );
    let out = start + input.len();
    let pages = (out + limit).div_ceil(65536);
    let current = memory.size(&store);
    if pages as u64 > current {
        memory.grow(&mut store, pages as u64 - current)?;
    }
    memory.write(&mut store, start, input)?;
    memory.data_mut(&mut store)[out..out + limit].fill(0);
    let run = instance.get_typed_func::<(i32, i32, i32, i32), i32>(&store, "generate")?;
    let n = run.call(
        &mut store,
        (start as i32, input.len() as i32, out as i32, limit as i32),
    )?;
    ensure!(n > 0 && n as usize <= limit, "invalid generator output");
    Ok(memory.data(&store)[out..out + n as usize].to_vec())
}

pub(super) fn pack(pkg: &Package) -> Result<Option<&String>> {
    let mut packs = pkg.files.iter().filter(|n| n.starts_with(PREFIX));
    let first = packs.next();
    ensure!(packs.next().is_none(), "duplicate generator package");
    Ok(first)
}

pub(super) fn read(root: &Path, path: &str) -> Result<Vec<u8>> {
    check_path(root, path)?;
    let file = fs::File::open(disk(root, path)).with_context(|| format!("missing input {path}"))?;
    ensure!(
        file.metadata()?.len() <= MAX as u64,
        "oversize generator input"
    );
    let mut data = Vec::new();
    file.take(MAX as u64 + 1).read_to_end(&mut data)?;
    ensure!(data.len() <= MAX, "oversize input");
    Ok(data)
}

pub(super) fn entry(zip: &mut ZipArchive<Cursor<Vec<u8>>>, name: &str) -> Result<Vec<u8>> {
    let file = zip.by_name(name)?;
    ensure!(
        file.compression() == zip::CompressionMethod::Stored && file.size() <= MAX as u64,
        "invalid recipe entry"
    );
    let mut data = Vec::new();
    file.take(MAX as u64 + 1).read_to_end(&mut data)?;
    ensure!(data.len() <= MAX, "oversize entry");
    Ok(data)
}

pub(super) fn asset(name: &str) -> bool {
    safe(name)
        && (name.starts_with("kanto.")
            || ["a/", "wb_sound_data.sdat/", "hgss/", "slot_"]
                .iter()
                .any(|prefix| name.starts_with(prefix)))
        && !name.ends_with(".lua")
        && !name.ends_with(".wasm")
}

pub(super) fn prepare(
    root: &Path,
    stage: &Path,
    from: &Path,
    pkg: &Package,
    required: &[roms::Rom],
) -> Result<Vec<String>> {
    let Some(path) = pack(pkg)? else {
        return Ok(vec![]);
    };
    let bytes = read(from, path)?;
    ensure!(
        hash(&bytes) == path[PREFIX.len()..],
        "invalid generator digest"
    );
    let mut zip = ZipArchive::new(Cursor::new(bytes))?;
    let jobs: Vec<Job> = serde_json::from_slice(&entry(&mut zip, "recipes.json")?)?;
    ensure!(!jobs.is_empty() && jobs.len() <= 256, "invalid job count");
    check_path(root, INDEX)?;
    let old: Cache = fs::read(root.join(INDEX))
        .ok()
        .and_then(|data| serde_json::from_slice(&data).ok())
        .unwrap_or_default();
    let mut next = Cache::new();
    let mut changes = Vec::new();
    let mut budget = LIMIT as usize;
    let mut names = BTreeSet::new();
    groups::prepare(root, stage, &mut zip, &old, &mut next, &mut changes)?;
    names.extend(next.keys().map(|n| n.to_ascii_lowercase()));
    for job in jobs {
        let name = job.output;
        let diploma = name == "diploma_art.lua" && job.sha256.is_some();
        ensure!(
            (asset(&name) || diploma)
                && names.insert(name.to_ascii_lowercase())
                && job.limit <= budget,
            "invalid generated asset {name}"
        );
        budget -= job.limit;
        let dest = if diploma {
            format!("mods/kanto/{name}")
        } else {
            format!("{LAYER}/{name}")
        };
        check_path(root, &dest)?;
        let code = entry(&mut zip, &format!("{}.wasm", job.module))?;
        let mut input = Vec::new();
        for path in job.inputs {
            let (kind, rel) = path.split_once('/').context("missing source")?;
            ensure!(safe(rel), "unsafe input");
            let data = match kind {
                "art" => art::decode(rel, entry(&mut zip, rel)?)?,
                "u32" => rel.parse::<u32>()?.to_le_bytes().to_vec(),
                "rom" => roms::input(root, required, rel)?,
                "raw" => read(root, &format!("heartgold/ipkj-v1/{rel}"))?,
                "library" => read(root, &format!("{}/{rel}", library::LAYER))?,
                "black" => read(root, &format!("extract/{rel}"))?,
                "base" if asset(rel) && !next.contains_key(rel) => {
                    read(root, &format!("mods/kanto/{rel}"))?
                }
                "base" | "generated" if next.contains_key(rel) && asset(rel) => {
                    let src = format!("{LAYER}/{rel}");
                    read(
                        if stage.join(&src).is_file() {
                            stage
                        } else {
                            root
                        },
                        &src,
                    )?
                }
                _ => anyhow::bail!("unsupported input {path}"),
            };
            ensure!(input.len() + data.len() + 8 <= MAX, "oversize inputs");
            input.extend((data.len() as u32).to_le_bytes());
            input.extend(data);
            input.resize(input.len().next_multiple_of(4), 0);
        }
        let key = format!("{}:{}:{}", hash(&code), hash(&input), job.limit);
        let cached = old
            .get(&name)
            .filter(|(k, h)| *k == key && read(root, &dest).is_ok_and(|d| hash(&d) == *h));
        let result = if let Some((_, h)) = cached {
            h.clone()
        } else {
            let data =
                execute(&code, &input, job.limit).with_context(|| format!("generator {name}"))?;
            let file = disk(stage, &dest);
            fs::create_dir_all(file.parent().unwrap())?;
            fs::write(file, &data)?;
            changes.push(dest);
            hash(&data)
        };
        ensure!(
            job.sha256.is_none_or(|h| h == result),
            "unexpected output {name}"
        );
        next.insert(name, (key, result));
    }
    for name in old.keys() {
        if asset(name) && !names.contains(&name.to_ascii_lowercase()) {
            changes.push(format!("{LAYER}/{name}"));
        }
    }
    if next != old {
        fs::create_dir_all(stage.join("tools"))?;
        fs::write(stage.join(INDEX), serde_json::to_vec(&next)?)?;
        changes.push(INDEX.into());
    }
    Ok(changes)
}

// Older clients left dropped map files and obsolete HGSS conversions
// mounted over Black. Only retire exact known builds, never a local edit.
fn retired(root: &Path, pkg: &Package, lists: &[&str]) -> Result<Vec<String>> {
    let active: BTreeSet<_> = pkg.files.iter().map(String::as_str).collect();
    let mut changes = BTreeSet::new();
    for row in lists.iter().flat_map(|list| list.lines()) {
        let (expected, member) = row.split_once("  ").context("invalid retirement list")?;
        ensure!(
            safe(member) && member.starts_with("a/"),
            "invalid retired member"
        );
        let path = format!("mods/kanto/{member}");
        if active.contains(path.as_str()) || !disk(root, &path).is_file() {
            continue;
        }
        check_path(root, &path)?;
        if hash(&fs::read(disk(root, &path))?) == expected {
            changes.insert(path);
        }
    }
    Ok(changes.into_iter().collect())
}

pub(super) fn mount(
    root: &Path,
    pkg: &Package,
    required: &[roms::Rom],
    paths: &mut Vec<String>,
) -> Result<()> {
    if pack(pkg)?.is_none() {
        return Ok(());
    }
    let work = root.join("tools/.generation");
    recover_at(root, &work)?;
    let mut changes = prepare(root, &work.join("new"), root, pkg, required)?;
    changes.extend(retired(
        root,
        pkg,
        &[
            include_str!("../../retired.sha256"),
            include_str!("../../../assets/heartgold/obsolete.sha256"),
        ],
    )?);
    if !changes.is_empty() {
        replace_files(root, &work, changes.iter().map(String::as_str))?;
        fs::remove_file(work.join("journal"))?;
        recover_at(root, &work)?;
    }
    paths.push(
        root.join(LAYER)
            .to_str()
            .context("invalid generation folder")?
            .to_owned(),
    );
    Ok(())
}

#[cfg(all(test, feature = "onboarding"))]
mod tests {
    use super::*;

    // A profile after both ROM imports, before any release.
    fn imported(repo: &Path, root: &Path) -> Result<()> {
        let recipes: BTreeMap<String, serde_json::Value> =
            serde_json::from_str(include_str!("../../generators/recipes.json"))?;
        for name in recipes.values()
            .filter_map(|j| j["inputs"].as_array())
            .flatten()
            .filter_map(|i| i.as_str()?.strip_prefix("black/data/"))
        {
            let dest = root.join("extract/data").join(name);
            fs::create_dir_all(dest.parent().unwrap())?;
            fs::copy(repo.join("extract/black/raw").join(name), dest)?;
        }
        fs::create_dir_all(root.join("heartgold/ipkj-v1"))?;
        let raw = repo.join("extract/heartgold/raw");
        for item in
            serde_json::from_slice::<Vec<serde_json::Value>>(&fs::read(raw.join("files.json"))?)?
        {
            let name = item["path"].as_str().unwrap();
            let dest = root.join("heartgold/ipkj-v1").join(name);
            fs::create_dir_all(dest.parent().unwrap())?;
            fs::copy(raw.join(name), dest)?;
        }
        // Keep the pinned offline import separate from generated overrides.
        for list in [
            "eidos/launcher/src-tauri/src/heartgold.sha256",
            "assets/heartgold/packs.sha256",
        ] {
            for line in fs::read_to_string(repo.join(list))?.lines() {
                let (_, rel) = line.split_once("  ").unwrap();
                let dest = root.join(".mods/kanto").join(rel);
                fs::create_dir_all(dest.parent().unwrap())?;
                fs::copy(repo.join("extract/heartgold/kanto/mods/kanto").join(rel), dest)?;
            }
        }
        // Model patches also read from this layer.
        fs::write(
            root.join("heartgold/ipkj-v1/files.json"),
            fs::read(raw.join("files.json"))?,
        )?;
        Ok(())
    }

    // Kenon's own compilation, with the hashes of its published manifest.
    fn maps_match_kenon(repo: &Path, root: &Path) -> Result<()> {
        let manifest = fs::read(repo.join("mods/kanto/kenon-map.json"))?;
        let manifest: serde_json::Value = serde_json::from_slice(&manifest)?;
        for name in [
            "a/0/0/8/1471", "a/0/0/8/1560", "a/0/1/4/282", "a/0/1/4/283", "a/0/1/4/284", "a/0/0/8/2289", "a/0/0/8/2290",
            "a/0/1/4/290", "a/1/7/6/80", "a/2/2/9/80", "a/2/2/9/72",
            "a/0/0/8/917", "a/0/0/8/2256", "a/0/1/4/293", "a/1/7/6/83", "a/2/2/9/83",
        ] {
            let data = fs::read(root.join(LAYER).join(name))?;
            assert!(data == fs::read(repo.join("mods/kanto").join(name))?, "{name}");
            assert_eq!(manifest["files"][format!("mod/{name}")], hash(&data), "{name}");
        }
        // The imported banks stay as distributed for the next launch's check.
        for name in ["a/0/1/4/284", "a/2/2/9/72"] {
            let base = fs::read(root.join(".mods/kanto").join(name))?;
            assert!(include_str!("../../../assets/heartgold/packs.sha256")
                .contains(&format!("{}  {name}", hash(&base))));
        }
        Ok(())
    }

    #[test]
    #[ignore = "set KANTO_PUBLISHED to a folder with the live manifest, its packages and channel.json"]
    fn published_client_gets_the_champion_room() -> Result<()> {
        let repo = Path::new(env!("CARGO_MANIFEST_DIR")).ancestors().nth(2).unwrap();
        let published = std::path::PathBuf::from(std::env::var("KANTO_PUBLISHED")?);
        let tmp = tempfile::tempdir()?;
        let root = tmp.path();
        imported(repo, root)?;
        library::prepare(root)?;
        let channel: Channel = serde_json::from_slice(&fs::read(published.join("channel.json"))?)?;
        let raw = fs::read(published.join("manifest.json"))?;
        let old = verify(&raw, &hex::decode(channel.key)?, false)?;
        let get = |dir: &Path, pkg: &Package| Ok(fs::read(dir.join(format!("{}.zip", pkg.sha256)))?);
        install(root, None, &old, &raw, || {}, |pkg| get(&published, pkg))?;
        mod_paths(root, &old)?;
        assert!(!root.join(LAYER).join("a/0/0/8/1560").exists());
        let before = fs::read(root.join(".mods/kanto/a/0/0/8/1560"))?;

        let out = std::process::Command::new("python3")
            .current_dir(repo.join("updates"))
            .args(["-c", "import sys, release; from pathlib import Path; home = Path(sys.argv[1]); \
                   key = release.signing_key(home); release.build(None, home / 'public', key); \
                   (home / 'pub').write_bytes(key.public_key().public_bytes_raw())"])
            .arg(root)
            .output()?;
        ensure!(out.status.success(), "{}", String::from_utf8_lossy(&out.stderr));
        let raw = fs::read(root.join("public/manifest.json"))?;
        let new = verify(&raw, &fs::read(root.join("pub"))?, false)?;
        assert!(new.min_engine <= old.min_engine, "needs a new application");
        assert!(!new.maps.as_ref().unwrap().files.iter().any(|n| n.ends_with("a/0/0/8/1560")));
        install(root, Some(&old), &new, &raw, || {}, |pkg| get(&root.join("public"), pkg))?;
        assert!(mod_paths(root, &new)?.contains(LAYER));
        maps_match_kenon(repo, root)?;
        assert_ne!(before, fs::read(root.join(LAYER).join("a/0/0/8/1560"))?);
        // The next launch has no network and nothing left to build.
        fs::remove_dir_all(root.join("public"))?;
        recover(root)?;
        mod_paths(root, &new)?;
        assert!(prepare(root, &root.join("test"), root, new.maps.as_ref().unwrap(), &[])?.is_empty());
        maps_match_kenon(repo, root)
    }

    #[test]
    #[ignore = "requires local ROM cache, deployment Python packages and WASI SDK"]
    fn real_recipes() -> Result<()> {
        let repo = Path::new(env!("CARGO_MANIFEST_DIR"))
            .parent()
            .unwrap()
            .parent()
            .unwrap();
        let tmp = tempfile::tempdir()?;
        let root = tmp.path();
        let publish = |mode: &str| -> Result<()> {
            let result = std::process::Command::new("python3")
                .current_dir(repo.join("updates"))
                .arg("generator_fixture.py")
                .arg(tmp.path())
                .arg(mode)
                .arg(env!("KANTO_BUNDLE"))
                .output()?;
            ensure!(
                result.status.success(),
                "{}",
                String::from_utf8_lossy(&result.stderr)
            );
            let public = root.join("public");
            let raw = fs::read(public.join("manifest.json"))?;
            let key = fs::read(root.join("pub"))?;
            let release = verify(&raw, &key, false)?;
            let previous = fs::read(root.join(STATE))
                .ok()
                .map(|old| verify(&old, &key, false))
                .transpose()?;
            if mode == "rom" {
                assert!(roms::require(root, &release.roms)
                    .unwrap_err()
                    .is::<roms::Missing>());
                assert_eq!(release.min_engine, 6);
                let path = root.join("demo.nds");
                roms::import(root, path.to_str().unwrap(), &release.roms[0])?;
                fs::remove_file(path)?;
            }
            install(
                root,
                previous.as_ref(),
                &release,
                &raw,
                || {},
                |pkg| Ok(fs::read(public.join(format!("{}.zip", pkg.sha256)))?),
            )?;
            recover(root)?;
            ensure!(
                mod_paths(root, &release)?.contains("tools/generated"),
                "missing generated layer"
            );
            Ok(())
        };
        imported(repo, root)?;
        library::prepare(root)?;
        publish("initial")?;
        maps_match_kenon(repo, root)?;
        // Simulate an interrupted move from the shared folder while the new
        // client has already reconstructed the ROM assets in .mods.
        let key = fs::read(root.join("pub"))?;
        let initial = verify(&fs::read(root.join(STATE))?, &key, false)?;
        for pkg in initial.packages.values().chain(&initial.maps) {
            for name in &pkg.files {
                let previous = root.join(name);
                fs::create_dir_all(previous.parent().unwrap())?;
                fs::rename(disk(root, name), previous)?;
            }
        }
        let converted = "mods/kanto/kanto.leaders";
        fs::copy(disk(root, converted), root.join(converted))?;
        fs::create_dir_all(root.join("mods/personal"))?;
        fs::write(
            root.join("mods/personal/eidos_mod.json"),
            br#"{"id":"personal","dependencies":["kanto"]}"#,
        )?;
        let channel = Channel {
            key: hex::encode(key),
            url: String::new(),
        };
        mod_folders::prepare(root, &channel, false)?;
        assert!(!root.join(converted).exists());
        assert!(mod_paths(root, &initial)?.ends_with("mods/personal"));
        assert!(!root.join("mods/kanto/eidos_mod.json").exists());
        ensure!(
            fs::read(root.join(".mods/kanto/diploma_art.lua"))?
                == fs::read(repo.join("mods/kanto/diploma_art.lua"))?,
            "Black diploma mismatch"
        );
        for name in ["slot_panel.lua", "slot_tiles.lua", "slot_painter.lua"] {
            ensure!(
                fs::read(root.join(".mods/kanto/generated").join(name))?
                    == fs::read(repo.join("mods/kanto").join(name))?,
                "casino {name}"
            );
        }
        for (name, digest) in [
            (
                "a/0/4/9/786",
                "f47303aebdd5e76b79e9fe5fe47ff15b139726d1bdc2bc2cc022d2a9be76a87c",
            ),
            (
                "kanto.followers",
                "6c1a4ad44c31f2a11227792405776571e49d39884f7ad0b2918b4c8aafeff586",
            ),
            (
                "hgss/overworld/65534.png",
                "fb43f79a9577059b2a83d165db0da0ee79ed4756532bad446a15757faca8ac44",
            ),
            (
                "kanto.holes",
                "cf8e4f0e237ea981599e9d33955d325d4ab133479abc5b2ca61d34168e911485",
            ),
            (
                "kanto.plate",
                "dab240332201eed974a760e4febe0442ad3a4d146b79d4e31fb626cd6da0beba",
            ),
        ] {
            assert_eq!(hash(&fs::read(root.join(LAYER).join(name))?), digest);
        }
        for name in ["kanto.badgecase", "kanto.badges", "kanto.leaders"] {
            let data = fs::read(root.join(LAYER).join(name))?;
            let reference = fs::read(repo.join("mods/kanto").join(name))?;
            ensure!(
                data == reference,
                "{name}: expected {} vs {} bytes, first mismatch {:?}",
                reference.len(),
                data.len(),
                reference.iter().zip(&data).position(|(a, b)| a != b)
            );
        }
        let stage = root.join("test");
        let index =
            || -> Result<Cache> { Ok(serde_json::from_slice(&fs::read(root.join(INDEX))?)?) };
        let initial = index()?;
        publish("updated")?;
        let updated = index()?;
        let changed: Vec<_> = updated
            .iter()
            .filter(|(k, v)| initial.get(*k) != Some(*v))
            .map(|(k, _)| k.as_str())
            .collect();
        assert_eq!(changed, ["kanto.holes"]);
        let holes = fs::read(root.join(LAYER).join("kanto.holes"))?;
        assert!(holes.chunks_exact(4).any(|p| p[3] == 128));
        let before = fs::read(root.join(STATE))?;
        let err = publish("broken").unwrap_err();
        ensure!(
            format!("{err:#}").contains("generator kanto.holes"),
            "{err:#}"
        );
        recover(root)?;
        assert_eq!(fs::read(root.join(STATE))?, before);
        assert_eq!(fs::read(root.join(LAYER).join("kanto.holes"))?, holes);
        let release = verify(&before, &fs::read(root.join("pub"))?, false)?;
        let pkg = release.maps.unwrap();
        assert!(prepare(root, &stage, root, &pkg, &[])?.is_empty());
        fs::write(root.join(LAYER).join("kanto.plate"), b"broken")?;
        assert_eq!(
            prepare(root, &stage, root, &pkg, &[])?,
            ["tools/generated/kanto.plate"]
        );
        publish("rom")?;
        assert_eq!(fs::read(root.join(LAYER).join("kanto.demo"))?, b"lacol");
        if let Ok(path) = std::env::var("B2") {
            roms::import(root, &path, &roms::sequel()?)?;
            publish("sequel")?;
            let jobs: BTreeMap<String, serde_json::Value> =
                serde_json::from_str(include_str!("../../generators/recipes.json"))?;
            for job in jobs.values().filter(|j| j["module"] == "pwt") {
                assert_eq!(
                    hash(&fs::read(root.join(LAYER).join(job["output"].as_str().unwrap()))?),
                    job["sha256"].as_str().unwrap()
                );
            }
        }
        Ok(())
    }
}

#[test]
fn retire_only_exact_obsolete_copies() -> Result<()> {
    let dir = tempfile::tempdir()?;
    let root = dir.path();
    fs::create_dir_all(root.join(".mods/kanto/a"))?;
    let pkg = Package {
        files: vec!["mods/kanto/a/3".into()],
        engine_version: None,
        sha256: String::new(),
        size: 0,
    };
    let mut rows = String::new();
    for i in 1..=3 {
        fs::write(
            root.join(format!(".mods/kanto/a/{i}")),
            if i == 2 { "edited" } else { "old" },
        )?;
        rows.push_str(&format!("{}  a/{i}\n", hash(b"old")));
    }
    assert_eq!(retired(root, &pkg, &[&rows])?, ["mods/kanto/a/1"]);
    Ok(())
}
