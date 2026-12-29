//! Offline baseline and local NitroFS conversion. Only the publisher needs Python.
use super::*;
use std::io::{Seek, SeekFrom};

const BUNDLE: &[u8] = include_bytes!(env!("KANTO_BUNDLE"));
const ROM_SIZE: u64 = 128 << 20;
type Archive<'a> = ZipArchive<Cursor<&'a [u8]>>;

#[derive(Deserialize)]
struct Recipe {
    sha256: String,
    sources: BTreeMap<String, Vec<u32>>,
    // output -> source group, offset, length, SHA-256
    files: BTreeMap<String, (String, usize, usize, String)>,
}

fn read(zip: &mut Archive, name: &str) -> Result<Vec<u8>> {
    let mut bytes = Vec::new();
    zip.by_name(name)?.read_to_end(&mut bytes)?;
    Ok(bytes)
}

pub(super) fn conversion_recipe() -> Result<Vec<u8>> {
    read(&mut Archive::new(Cursor::new(BUNDLE))?, "recipe.zip")
}

pub(super) fn library_recipe() -> Result<Vec<u8>> {
    read(&mut Archive::new(Cursor::new(BUNDLE))?, "hgss.zip")
}

fn hash(data: &[u8]) -> String {
    hex::encode(digest::digest(&digest::SHA256, data))
}

fn put(root: &Path, path: &str, data: &[u8]) -> Result<()> {
    check_path(root, path)?;
    let dest = disk(root, path);
    fs::create_dir_all(dest.parent().unwrap())?;
    let tmp = root.join("tools/import.tmp");
    if tmp.is_symlink() {
        anyhow::bail!("linked import file");
    }
    fs::write(&tmp, data)?;
    fs::rename(tmp, dest)?;
    Ok(())
}

pub(super) fn seed(root: &Path, channel: &Channel) -> Result<u64> {
    let key = hex::decode(&channel.key)?;
    recover(root)?;
    fs::create_dir_all(root.join("profile/saves"))?;
    let mut bundle = Archive::new(Cursor::new(BUNDLE))?;
    let raw = read(&mut bundle, "manifest.json")?;
    let baseline = verify(&raw, &key, false)?;
    let marker = root.join("tools/baseline");
    let id = hash(BUNDLE);
    let seeded = fs::read_to_string(&marker).ok().as_ref() == Some(&id);
    let state = root.join(STATE);
    let mut current = if state.exists() {
        Some(verify(&fs::read(state)?, &key, false)?)
    } else {
        None
    };
    // A remote application includes the baseline built before its publication.
    // Preserve more recent signed content, even on the first offline restart.
    if !seeded {
        if let Some(old) = &mut current {
            old.maps = None;
        }
    }
    if current
        .as_ref()
        .is_none_or(|old| !seeded && old.revision <= baseline.revision)
    {
        install(
            root,
            current.as_ref(),
            &baseline,
            &raw,
            || {},
            |p| read(&mut bundle, &format!("{}.zip", p.sha256)),
        )?;
        recover(root)?;
    }
    if !seeded {
        for i in 0..bundle.len() {
            let mut file = bundle.by_index(i)?;
            if !file.name().starts_with("mods/") {
                continue;
            }
            let mut data = Vec::new();
            file.read_to_end(&mut data)?;
            put(root, file.name(), &data)?;
        }
        put(root, "tools/baseline", id.as_bytes())?;
    }
    Ok(baseline.revision)
}

fn theme(root: &Path) -> Result<()> {
    check_path(root, "tools/ui")?;
    fs::create_dir_all(root.join("tools/ui"))?;
    let mut bundle = Archive::new(Cursor::new(BUNDLE))?;
    for name in [
        "tools/ui/home.png",
        "tools/ui/setup.png",
        "tools/ui/buttons.png",
    ] {
        let bytes = read(&mut bundle, name)?;
        if fs::read(root.join(name)).ok().as_ref() != Some(&bytes) {
            put(root, name, &bytes)?;
        }
    }
    Ok(())
}

fn read_at(file: &mut fs::File, pos: u64, size: usize) -> Result<Vec<u8>> {
    ensure!(pos + size as u64 <= ROM_SIZE, "invalid NitroFS range");
    file.seek(SeekFrom::Start(pos))?;
    let mut bytes = vec![0; size];
    file.read_exact(&mut bytes)?;
    Ok(bytes)
}

// Keep this outside extract/ (Black can replace it), mods/ and the updater journal.
const LIBRARY: &str = "heartgold/ipkj-v1";

#[derive(Deserialize, serde::Serialize)]
struct Entry {
    id: u32,
    path: String,
    size: usize,
    sha256: String,
    #[serde(default, skip_serializing_if = "Option::is_none")]
    members: Option<Vec<(usize, usize)>>,
}

// Only the archives used by signed conversions must match their reference.
// Unrelated overlays, version-specific data and translations can vary.
fn protected_inputs(recipe: &Recipe, files: &[Entry]) -> Result<BTreeSet<String>> {
    let mut inputs = BTreeSet::new();
    for &id in recipe.sources.values().flatten() {
        inputs.insert(
            files
                .get(id as usize)
                .context("invalid source")?
                .path
                .clone(),
        );
    }
    let bytes = library_recipe()?;
    let groups: Vec<library::Group> = serde_json::from_slice(&read(
        &mut Archive::new(Cursor::new(&bytes))?,
        "library.json",
    )?)?;
    for group in groups {
        inputs.extend(group.inputs.into_iter().map(|(name, _)| name));
    }
    #[derive(Deserialize)]
    struct Job {
        #[serde(default)]
        inputs: Vec<String>,
    }
    let jobs: BTreeMap<String, Job> =
        serde_json::from_str(include_str!("../../generators/recipes.json"))?;
    for job in jobs.values() {
        inputs.extend(
            job.inputs
                .iter()
                .filter_map(|s| s.strip_prefix("raw/").map(str::to_owned)),
        );
    }
    Ok(inputs)
}

// Re-index variant NARCs such as SoulSilver's a/1/3/3. Never use an offset
// from the player's index to select a conversion input.
fn spans(data: &[u8]) -> Option<Vec<(usize, usize)>> {
    if data.get(..4)? != b"NARC" || data.get(16..20)? != b"BTAF" {
        return None;
    }
    let word = |i: usize| data.get(i..i + 4).map(number).filter(|n| *n <= data.len());
    let count = number(data.get(24..28)?) & 65535;
    let names = 16 + word(20)?;
    if names < 28 + 8 * count || data.get(names..names + 4)? != b"BTNF" {
        return None;
    }
    let body = names + word(names + 4)?;
    if data.get(body..body + 4)? != b"GMIF" {
        return None;
    }
    (0..count)
        .map(|i| {
            let first = word(28 + i * 8)?;
            let last = word(32 + i * 8)?;
            data.get(body + 8 + first..body + 8 + last)?;
            Some((body + 8 + first, last - first))
        })
        .collect()
}

fn extract_library(
    root: &Path,
    file: &mut fs::File,
    files: &mut [Entry],
    required: &BTreeSet<String>,
    digest: &str,
) -> Result<()> {
    let fat = number(&read_at(file, 0x48, 4)?) as u64;
    let table = read_at(file, fat, 8 * files.len())?;
    let mut total = 0;
    for (id, (entry, range)) in files.iter_mut().zip(table.chunks_exact(8)).enumerate() {
        let start = number(range);
        let end = number(&range[4..]);
        ensure!(
            entry.id as usize == id && start <= end && (start == end || start >= 512),
            "invalid NitroFS file {id}"
        );
        total += end - start;
        ensure!(total <= ROM_SIZE as usize, "oversize HGSS data");
        let bytes = read_at(file, start as u64, end - start)?;
        let actual = hash(&bytes);
        if actual != entry.sha256 {
            ensure!(
                !required.contains(&entry.path),
                "Incompatible HGSS archive {}",
                entry.path
            );
            entry.sha256 = actual;
            entry.size = bytes.len();
            entry.members = spans(&bytes);
        }
    }
    // Validate the entire cartridge before replacing a working local library.
    for (entry, range) in files.iter().zip(table.chunks_exact(8)) {
        let bytes = read_at(file, number(range) as u64, entry.size)?;
        ensure!(hash(&bytes) == entry.sha256, "ROM changed during import");
        put(root, &format!("{LIBRARY}/{}", entry.path), &bytes)?;
    }
    put(root, &format!("{LIBRARY}/source.sha256"), digest.as_bytes())?;
    put(
        root,
        &format!("{LIBRARY}/files.json"),
        &serde_json::to_vec(files)?,
    )
}

fn convert(root: &Path, recipe: &Recipe, zip: &mut Archive, files: &[Entry]) -> Result<bool> {
    // Use the embedded index, never untrusted offsets or paths from the writable cache.
    for (group, ids) in &recipe.sources {
        let mut source = Vec::new();
        for id in ids {
            let item = files.get(*id as usize).context("unknown NitroFS ID")?;
            let path = format!("{LIBRARY}/{}", item.path);
            check_path(root, &path)?;
            let path = root.join(path);
            if !path.is_file() || path.metadata()?.len() != item.size as u64 {
                return Ok(false);
            }
            let bytes = fs::read(path)?;
            if hash(&bytes) != item.sha256 {
                return Ok(false);
            }
            source.extend(bytes);
        }
        let output = patch(&source, &read(zip, group)?)?;
        for (name, (kind, start, len, expected)) in &recipe.files {
            let buffer = if kind == group {
                &output
            } else if kind == "sdat" && group == "sound" {
                &source
            } else {
                continue;
            };
            let bytes = buffer
                .get(*start..start + len)
                .context("invalid output range")?;
            ensure!(hash(bytes) == *expected, "conversion mismatch: {name}");
            put(root, &format!("mods/kanto/{name}"), bytes)?;
        }
    }
    Ok(true)
}

fn recipe(bytes: &[u8]) -> Result<(Archive<'_>, Recipe)> {
    let mut zip = Archive::new(Cursor::new(bytes))?;
    let recipe = serde_json::from_slice(&read(&mut zip, "index.json")?)?;
    Ok((zip, recipe))
}

pub(super) fn imported(_: &Path) -> Result<BTreeSet<String>> {
    let bytes = read(&mut Archive::new(Cursor::new(BUNDLE))?, "recipe.zip")?;
    let (_, recipe) = recipe(&bytes)?;
    let names = recipe.files.into_keys();
    Ok(names.map(|name| format!("mods/kanto/{name}")).collect())
}

fn gold(root: &Path, path: Option<&str>) -> Result<i32> {
    let bytes = read(&mut Archive::new(Cursor::new(BUNDLE))?, "recipe.zip")?;
    let (mut zip, recipe) = recipe(&bytes)?;
    let complete = || {
        recipe.files.iter().all(|(name, (_, _, _, expected))| {
            fs::read(root.join(".mods/kanto").join(name))
                .is_ok_and(|bytes| hash(&bytes) == *expected)
        })
    };
    let index = read(&mut zip, "files.json")?;
    let mut files: Vec<Entry> = serde_json::from_slice(&index)?;
    let required = protected_inputs(&recipe, &files)?;
    if let Some(path) = path {
        let mut file = roms::open_rom(path)?;
        let header = roms::header(&mut file)?;
        if !matches!(&header[12..16], b"IPKJ" | b"IPGJ")
            || number(&header[0x4c..]) != files.len() * 8
        {
            return Ok(2);
        }
        let digest = roms::hash(&mut file, 512 << 20)?;
        extract_library(root, &mut file, &mut files, &required, &digest)?;
    } else {
        check_path(root, &format!("{LIBRARY}/files.json"))?;
        let cached = fs::read(root.join(LIBRARY).join("files.json")).unwrap_or_default();
        let Ok(saved) = serde_json::from_slice::<Vec<Entry>>(&cached) else {
            return Ok(2);
        };
        if saved.len() != files.len() {
            return Ok(2);
        }
        for (reference, item) in files.iter().zip(saved) {
            if item.id != reference.id
                || item.path != reference.path
                || (required.contains(&reference.path) && item.sha256 != reference.sha256)
            {
                return Ok(2);
            }
            let name = format!("{LIBRARY}/{}", reference.path);
            check_path(root, &name)?;
            if !fs::read(root.join(name))
                .is_ok_and(|bytes| bytes.len() == item.size && hash(&bytes) == item.sha256)
            {
                return Ok(2);
            }
        }
        if complete() {
            return Ok(0);
        }
    }
    if !convert(root, &recipe, &mut zip, &files)? {
        return Ok(2);
    }
    ensure!(complete(), "incomplete HeartGold conversion");
    Ok(0)
}

// 0 ready, 1 error (message in out), 2 missing or wrong ROM.
#[no_mangle]
unsafe extern "C" fn kanto_import(
    root: *const c_char,
    setup: i32,
    rom: *const c_char,
    out: *mut c_char,
    capacity: usize,
) -> i32 {
    let result = std::panic::catch_unwind(|| -> Result<i32> {
        let root = Path::new(CStr::from_ptr(root).to_str()?);
        // The Windows bootstrap consumes the active DLL's conversion recipe
        // and exclusions. Recover these files on upgrades and rollbacks.
        #[cfg(windows)]
        if rom.is_null() && setup == 0 {
            let mut bundle = Archive::new(Cursor::new(BUNDLE))?;
            for name in [
                "tools/hgss.zip",
                "tools/recipe.zip",
                "tools/heartgold.sha256",
                "tools/scenario/heartgold/packs.sha256",
            ] {
                check_path(root, name)?;
                let bytes = read(
                    &mut bundle,
                    if name.ends_with(".zip") {
                        &name[6..]
                    } else {
                        name
                    },
                )?;
                if fs::read(root.join(name)).ok().as_ref() != Some(&bytes) {
                    put(root, name, &bytes)?;
                }
            }
        }
        if setup == 2 {
            let sequel = roms::sequel()?;
            if !rom.is_null() {
                roms::import(root, CStr::from_ptr(rom).to_str()?, &sequel)?;
            }
            return match roms::require(root, &[sequel]) {
                Ok(()) => Ok(0),
                Err(e) if e.is::<roms::Missing>() => Ok(2),
                Err(e) => Err(e),
            };
        }
        if setup != 0 {
            theme(root)?;
            return Ok(0);
        }
        gold(
            root,
            if rom.is_null() {
                None
            } else {
                Some(CStr::from_ptr(rom).to_str()?)
            },
        )
    });
    let text = match result {
        Ok(Ok(status)) => return status,
        Ok(Err(err)) => format!("{err:#}"),
        Err(_) => "Could not import game resources.".into(),
    };
    if capacity > 0 {
        let len = text.len().min(capacity - 1);
        std::ptr::copy_nonoverlapping(text.as_ptr(), out.cast(), len);
        *out.add(len) = 0;
    }
    1
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;

    #[test]
    fn rejects_invalid_delta() {
        assert!(patch(&[], &[0; 7]).is_err());
        assert!(patch(&[], &[255; 8]).is_err());
        assert!(patch(&[], &[0; 9]).is_err());
    }

    #[test]
    fn local_conversion_matches_desktop() -> Result<()> {
        // Recreate just the FAT and file data, without cartridge headers or code.
        let raw = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../extract/heartgold/raw");
        let files: Vec<serde_json::Value> =
            serde_json::from_slice(&fs::read(raw.join("files.json"))?)?;
        let mut bundle = Archive::new(Cursor::new(BUNDLE))?;
        let bytes = read(&mut bundle, "recipe.zip")?;
        let mut zip = Archive::new(Cursor::new(&bytes))?;
        let recipe: Recipe = serde_json::from_slice(&read(&mut zip, "index.json")?)?;
        let folder = tempfile::tempdir()?;
        let root = folder.path();
        fs::create_dir(root.join("tools"))?;
        let mut file = tempfile::tempfile()?;
        let fat = 512u32;
        file.seek(SeekFrom::Start(0x48))?;
        file.write_all(&fat.to_le_bytes())?;
        let mut offset = fat + 8 * files.len() as u32;
        for (i, item) in files.iter().enumerate() {
            let id = i as u32;
            assert_eq!(item["id"], id);
            let block = fs::read(raw.join(item["path"].as_str().unwrap()))?;
            file.seek(SeekFrom::Start(u64::from(fat + 8 * id)))?;
            file.write_all(&offset.to_le_bytes())?;
            file.write_all(&(offset + block.len() as u32).to_le_bytes())?;
            file.seek(SeekFrom::Start(offset.into()))?;
            file.write_all(&block)?;
            offset += block.len() as u32;
        }
        assert_eq!(gold(root, None)?, 2);
        let index = read(&mut zip, "files.json")?;
        let mut entries: Vec<Entry> = serde_json::from_slice(&index)?;
        assert_eq!(entries.len(), files.len());
        let required = protected_inputs(&recipe, &entries)?;
        extract_library(root, &mut file, &mut entries, &required, &recipe.sha256)?;
        drop(file);
        library::prepare(root)?;
        let converted = root.join(library::LAYER);
        for name in [
            "hgss/sprites.json",
            "hgss/3d/index.json",
            "wb_sound_data.sdat/sdat.txt",
        ] {
            assert!(converted.join(name).is_file(), "{name}");
        }
        fs::remove_file(converted.join("hgss/sprites.json"))?;
        library::prepare(root)?;
        assert!(converted.join("hgss/sprites.json").is_file());
        for entry in &entries {
            let data = fs::read(root.join(LIBRARY).join(&entry.path))?;
            assert_eq!(hash(&data), entry.sha256);
        }
        assert_eq!(gold(root, None)?, 0);
        let mut count = 0;
        for list in [
            include_str!("../../../assets/heartgold/packs.sha256"),
            include_str!("../../../eidos/launcher/src-tauri/src/heartgold.sha256"),
        ] {
            for line in list.lines() {
                let (digest, name) = line.split_once("  ").unwrap();
                assert_eq!(
                    hash(&fs::read(root.join(".mods/kanto").join(name))?),
                    digest,
                    "{name}"
                );
                count += 1;
            }
        }
        assert_eq!(recipe.files.len(), count);
        let target = root.join(".mods/kanto/kanto.leaders");
        let expected = fs::read(&target)?;
        fs::write(&target, b"broken")?;
        assert_eq!(gold(root, None)?, 0);
        assert_eq!(fs::read(&target)?, expected);
        let input = root.join(LIBRARY).join("a/0/4/0");
        fs::write(&input, vec![0; input.metadata()?.len() as usize])?;
        assert_eq!(gold(root, None)?, 2);
        fs::remove_file(&target)?;
        assert_eq!(gold(root, None)?, 2);
        fs::write(&target, expected)?;
        fs::remove_dir_all(root.join(LIBRARY))?;
        assert_eq!(gold(root, None)?, 2);
        Ok(())
    }
    #[test]
    #[ignore = "requires local cartridge images"]
    fn cartridge_pairs() -> Result<()> {
        let home = tempfile::tempdir()?;
        let root = home.path();
        fs::create_dir(root.join("tools"))?;
        let r = roms::sequel()?;
        assert!(roms::import(root, &std::env::var("SS")?, &r).is_err());
        assert_eq!(gold(root, Some(&std::env::var("W2")?))?, 2);
        fs::create_dir_all(root.join("roms"))?;
        fs::write(root.join("roms/pwt-418.narc"), b"partial")?;
        assert!(roms::require(root, std::slice::from_ref(&r)).is_err());
        for var in ["B2", "W2"] {
            let path = std::env::var(var)?;
            roms::import(root, &path, &r)?;
            roms::require(root, std::slice::from_ref(&r))?;
            assert_eq!(
                roms::input(root, std::slice::from_ref(&r), "black2/418")?.len(),
                1170896
            );
            // Later signed recipes can read any member after the picker closes.
            let mut rom = fs::File::open(&path)?;
            let h = roms::header(&mut rom)?;
            let count = number(&h[0x4c..]) / 8;
            let mut table = vec![0; count * 8];
            rom.seek(SeekFrom::Start(number(&h[0x48..]) as u64))?;
            rom.read_exact(&mut table)?;
            let cache = root.join("roms/black2.nitro");
            let mut size = 4 + 4 * count + 32;
            for (id, row) in table.chunks_exact(8).enumerate() {
                let start = number(row);
                let len = number(&row[4..]) - start;
                size += len;
                if [0, 373, 418, count - 1].contains(&id) {
                    let actual =
                        roms::input(root, std::slice::from_ref(&r), &format!("black2/{id}"))?;
                    let mut expected = vec![0; len];
                    rom.seek(SeekFrom::Start(start as u64))?;
                    rom.read_exact(&mut expected)?;
                    assert!(actual == expected);
                }
            }
            assert_eq!(fs::metadata(&cache)?.len(), size as u64);
            assert!(
                roms::input(root, std::slice::from_ref(&r), &format!("black2/{count}")).is_err()
            );
            fs::OpenOptions::new()
                .write(true)
                .open(cache)?
                .set_len(size as u64 - 1)?;
            assert!(roms::require(root, std::slice::from_ref(&r))
                .unwrap_err()
                .is::<roms::Missing>());
        }
        for var in ["HG", "SS"] {
            let path = std::env::var(var)?;
            assert_eq!(gold(root, Some(&path))?, 0);
            assert_eq!(gold(root, None)?, 0);
            library::prepare(root)?;
            fs::remove_dir_all(root.join(library::LAYER))?;
        }
        Ok(())
    }
}
