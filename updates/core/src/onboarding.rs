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

fn hash(data: &[u8]) -> String {
    hex::encode(digest::digest(&digest::SHA256, data))
}

fn put(root: &Path, path: &str, data: &[u8]) -> Result<()> {
    check_path(root, path)?;
    let dest = root.join(path);
    fs::create_dir_all(dest.parent().unwrap())?;
    let tmp = root.join("tools/import.tmp");
    if tmp.is_symlink() {
        anyhow::bail!("linked import file");
    }
    fs::write(&tmp, data)?;
    fs::rename(tmp, dest)?;
    Ok(())
}

pub(super) fn seed(root: &Path, channel: &Channel) -> Result<()> {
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
    // A new application always starts from its own content, then updates. The state
    // left by a client without map support can list maps it never installed.
    if !seeded {
        if let Some(old) = &mut current {
            old.maps = None;
        }
    }
    if !seeded || current.is_none() {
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
    Ok(())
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

fn number(bytes: &[u8]) -> usize {
    u32::from_le_bytes(bytes[..4].try_into().unwrap()) as usize
}

// The signed app contains the control, difference and literal blocks in a ZIP.
fn patch(source: &[u8], data: &[u8]) -> Result<Vec<u8>> {
    ensure!(data.len() >= 8, "truncated patch");
    let (a, b) = (number(data), number(&data[4..]));
    ensure!(a % 24 == 0 && a + b <= data.len() - 8, "invalid patch");
    let (control, payload) = data[8..].split_at(a);
    let (mut diff, mut extra) = payload.split_at(b);
    let mut pos = 0i64;
    let mut result = Vec::with_capacity(payload.len());
    for row in control.chunks_exact(24) {
        let n = number(row);
        let m = number(&row[8..]);
        let seek = u64::from_le_bytes(row[16..].try_into()?);
        ensure!(n <= diff.len() && m <= extra.len(), "invalid block");
        for &d in &diff[..n] {
            result.push(
                source
                    .get(pos as usize)
                    .copied()
                    .unwrap_or(0)
                    .wrapping_add(d),
            );
            pos += 1;
        }
        result.extend_from_slice(&extra[..m]);
        diff = &diff[n..];
        extra = &extra[m..];
        let offset = (seek & i64::MAX as u64) as i64;
        pos += if seek >> 63 == 0 { offset } else { -offset };
    }
    ensure!(diff.is_empty() && extra.is_empty(), "incomplete patch");
    Ok(result)
}

fn read_at(file: &mut fs::File, pos: u64, size: usize) -> Result<Vec<u8>> {
    ensure!(pos + size as u64 <= ROM_SIZE, "invalid NitroFS range");
    file.seek(SeekFrom::Start(pos))?;
    let mut bytes = vec![0; size];
    file.read_exact(&mut bytes)?;
    Ok(bytes)
}

fn convert(root: &Path, recipe: &Recipe, zip: &mut Archive, file: &mut fs::File) -> Result<()> {
    let fat = number(&read_at(file, 0x48, 4)?) as u64;
    for (group, ids) in &recipe.sources {
        let mut source = Vec::new();
        for id in ids {
            let entry = read_at(file, fat + 8 * u64::from(*id), 8)?;
            let start = number(&entry);
            let end = number(&entry[4..]);
            ensure!(end >= start, "invalid NitroFS file");
            source.extend(read_at(file, start as u64, end - start)?);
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
    Ok(())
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

fn gold(root: &Path, path: Option<&Path>) -> Result<i32> {
    let bytes = read(&mut Archive::new(Cursor::new(BUNDLE))?, "recipe.zip")?;
    let (mut zip, recipe) = recipe(&bytes)?;
    if let Some(path) = path {
        let mut file = fs::File::open(path)?;
        let mut sha = digest::Context::new(&digest::SHA256);
        let mut buf = vec![0; 256 * 1024];
        let mut size = 0;
        loop {
            let n = file.read(&mut buf)?;
            if n == 0 {
                break;
            }
            size += n as u64;
            if size > ROM_SIZE {
                return Ok(2);
            }
            sha.update(&buf[..n]);
        }
        if size != ROM_SIZE || hex::encode(sha.finish()) != recipe.sha256 {
            return Ok(2);
        }
        convert(root, &recipe, &mut zip, &mut file)?;
    }
    for (name, (_, _, _, digest)) in &recipe.files {
        let dest = root.join("mods/kanto").join(name);
        if !dest.is_file() || hash(&fs::read(dest)?) != *digest {
            ensure!(path.is_none(), "missing conversion output: {name}");
            return Ok(2);
        }
    }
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
        if setup != 0 {
            theme(root)?;
            return Ok(0);
        }
        gold(
            root,
            if rom.is_null() {
                None
            } else {
                Some(Path::new(CStr::from_ptr(rom).to_str()?))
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
        // Test the converter independently of header verification. Recreate
        // only the file table and source blocks from the read-only local cache.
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
        for &id in recipe.sources.values().flatten() {
            let item = &files[id as usize];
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
        convert(root, &recipe, &mut zip, &mut file)?;
        assert_eq!(gold(root, None)?, 0);
        let mut count = 0;
        for list in [
            include_str!("../../../scenario/heartgold/packs.sha256"),
            include_str!("../../../eidos/launcher/src-tauri/src/heartgold.sha256"),
        ] {
            for line in list.lines() {
                let (digest, name) = line.split_once("  ").unwrap();
                assert_eq!(
                    hash(&fs::read(root.join("mods/kanto").join(name))?),
                    digest,
                    "{name}"
                );
                count += 1;
            }
        }
        assert_eq!(recipe.files.len(), count);
        fs::write(root.join("mods/kanto/kanto.leaders"), b"broken")?;
        assert_eq!(gold(root, None)?, 2);
        Ok(())
    }
}
