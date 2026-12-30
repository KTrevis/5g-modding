//! Additional DS imports. Only a signed list can request an import. Cache
//! NitroFS data in file-ID order, without the header or ARM executables.
use super::*;
use std::io::{BufWriter, Seek, SeekFrom, Write};

const MAX: u64 = 512 << 20;
const WAITING: &str = "tools/required-release.json";

#[derive(Clone, Deserialize, serde::Serialize)]
#[serde(deny_unknown_fields)]
pub(super) struct Rom {
    id: String,
    title: String,
    code: String,
    size: u64,
    sha256: String,
    cache_sha256: String,
}

pub(super) fn validate(list: &[Rom]) -> Result<()> {
    ensure!(list.len() <= 32, "too many required ROMs");
    let mut ids = BTreeSet::new();
    let mut hashes = BTreeSet::new();
    for r in list {
        ensure!(
            r.id.len() <= 32
                && r.id.as_bytes().first().is_some_and(u8::is_ascii_lowercase)
                && r.id
                    .bytes()
                    .all(|v| v.is_ascii_lowercase() || v.is_ascii_digit() || v == b'_')
                && !matches!(r.id.as_str(), "black" | "heartgold")
                && ids.insert(&r.id)
                && !r.title.trim().is_empty()
                && r.title.len() <= 120
                && !r.title.chars().any(char::is_control)
                && r.code.len() == 4
                && r.code
                    .bytes()
                    .all(|c| c.is_ascii_uppercase() || c.is_ascii_digit())
                && !matches!(r.code.as_str(), "IRBO" | "IPKJ")
                && (512..=MAX).contains(&r.size)
                && hashes.insert(&r.sha256)
                && [&r.sha256, &r.cache_sha256].iter().all(|h| h.len() == 64
                    && h.bytes()
                        .all(|c| c.is_ascii_hexdigit() && !c.is_ascii_uppercase())),
            "invalid required ROM"
        );
    }
    Ok(())
}

#[derive(Debug)]
pub(super) struct Missing(pub String);
impl std::fmt::Display for Missing {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(
            f,
            "Missing required ROM: {}",
            self.0.lines().next().unwrap_or_default()
        )
    }
}
impl std::error::Error for Missing {}

// A compatible translation or revision has its own local NitroFS checksum.
const SEQUEL_CACHE: &str = "roms/black2.nitro";

pub(super) fn sequel() -> Result<Rom> {
    let list: Vec<Rom> = serde_json::from_str(include_str!("../../roms.json"))?;
    list.into_iter()
        .find(|r| r.id == "black2")
        .context("missing sequel descriptor")
}

fn is_sequel(r: &Rom) -> bool {
    r.id == "black2"
        && sequel().is_ok_and(|base| base.sha256 == r.sha256 && base.cache_sha256 == r.cache_sha256)
}

pub(super) fn header(file: &mut fs::File) -> Result<[u8; 512]> {
    file.rewind()?;
    let mut h = [0; 512];
    file.read_exact(&mut h)?;
    let mut crc = 0xffffu16;
    for b in &h[..0x15e] {
        crc ^= *b as u16;
        for _ in 0..8 {
            crc = (crc >> 1) ^ if crc & 1 != 0 { 0xa001 } else { 0 };
        }
    }
    ensure!(
        crc.to_le_bytes() == h[0x15e..0x160],
        "Damaged DS cartridge header"
    );
    Ok(h)
}

// Match only the portrait members consumed by pwt.c. Edits to unrelated
// trainers, padding or executables must not invalidate a compatible cartridge.
fn trainer_data(bank: &[u8]) -> Option<()> {
    let word = |i: usize| {
        bank.get(i..i + 4)
            .map(models::number)
            .filter(|n| *n <= bank.len())
    };
    if bank.get(..4)? != b"NARC" || bank.get(16..20)? != b"BTAF" || word(24)? != 1504 {
        return None;
    }
    let names = 16 + word(20)?;
    if names < 28 + 1504 * 8 || bank.get(names..names + 4)? != b"BTNF" {
        return None;
    }
    let data = names + word(names + 4)?;
    if bank.get(data..data + 4)? != b"GMIF" {
        return None;
    }
    let jobs: serde_json::Value =
        serde_json::from_str(include_str!("../../generators/recipes.json")).ok()?;
    let mut matched = false;
    for job in jobs.as_object()?.values().filter(|j| j["module"] == "pwt") {
        let i = job["inputs"][0]
            .as_str()?
            .strip_prefix("u32/")?
            .parse::<usize>()
            .ok()?;
        if i >= 1504 {
            return None;
        }
        matched = true;
        let pos = 28 + 8 * i;
        let bytes = bank.get(data + 8 + word(pos)?..data + 8 + word(pos + 4)?)?;
        if bytes.len() as u64 != job["limit"].as_u64()?
            || generators::hash(bytes) != job["sha256"].as_str()?
        {
            return None;
        }
    }
    matched.then_some(())
}

fn valid_sequel(path: &Path) -> Result<bool> {
    let mut file = fs::File::open(path)?;
    let len = file.metadata()?.len();
    ensure!(
        (36..=MAX + (1 << 20)).contains(&len),
        "invalid sequel cache size"
    );
    let mut digest = digest::Context::new(&digest::SHA256);
    let mut remaining = len - 32;
    let mut buf = vec![0; 256 << 10];
    while remaining > 0 {
        let n = remaining.min(buf.len() as u64) as usize;
        file.read_exact(&mut buf[..n])?;
        digest.update(&buf[..n]);
        remaining -= n as u64;
    }
    let mut expected = [0; 32];
    file.read_exact(&mut expected)?;
    Ok(digest.finish().as_ref() == expected && trainer_data(&read_member(path, 418)?).is_some())
}

fn filename(r: &Rom) -> String {
    format!("roms/{}.nitro", r.sha256)
}

pub(super) fn hash(file: &mut fs::File, max: u64) -> Result<String> {
    file.rewind()?;
    let mut sha = digest::Context::new(&digest::SHA256);
    let mut buf = vec![0; 256 << 10];
    let mut total = 0;
    loop {
        let n = file.read(&mut buf)?;
        if n == 0 {
            break;
        }
        total += n as u64;
        ensure!(total <= max, "oversize ROM data");
        sha.update(&buf[..n]);
    }
    Ok(hex::encode(sha.finish()))
}

fn missing(r: &Rom) -> Result<anyhow::Error> {
    Ok(Missing(format!(
        "{} ({})\n{}\n{}",
        r.title,
        if is_sequel(r) { "B2/W2" } else { &r.code },
        r.id,
        serde_json::to_string(r)?
    ))
    .into())
}

pub(super) fn require(root: &Path, list: &[Rom]) -> Result<()> {
    for r in list {
        if is_sequel(r) {
            check_path(root, SEQUEL_CACHE)?;
            let path = root.join(SEQUEL_CACHE);
            if path.exists() {
                if valid_sequel(&path).unwrap_or(false) {
                    continue;
                }
                return Err(missing(r)?);
            }
        }
        let path = filename(r);
        check_path(root, &path)?;
        if !fs::File::open(root.join(path))
            .is_ok_and(|mut f| hash(&mut f, MAX + (1 << 20)).is_ok_and(|h| h == r.cache_sha256))
        {
            return Err(missing(r)?);
        }
    }
    Ok(())
}

// Keep the signed requirements if the player closes the picker or goes offline.
pub(super) fn remember(root: &Path, raw: &[u8]) -> Result<()> {
    let tmp = "tools/required-release.tmp";
    check_path(root, WAITING)?;
    check_path(root, tmp)?;
    fs::write(root.join(tmp), raw)?;
    fs::rename(root.join(tmp), root.join(WAITING))?;
    Ok(())
}

pub(super) fn waiting(root: &Path, key: &[u8], native: bool) -> Result<Option<Release>> {
    check_path(root, WAITING)?;
    if !root.join(WAITING).exists() {
        return Ok(None);
    }
    Ok(Some(verify(&fs::read(root.join(WAITING))?, key, native)?))
}

pub(super) fn clear(root: &Path) {
    let _ = fs::remove_file(root.join(WAITING));
}

fn copy_nitro(rom: &mut fs::File, r: &Rom, out: &mut impl Write) -> Result<()> {
    let size = rom.metadata()?.len();
    let header = if is_sequel(r) {
        let h = header(rom)?;
        ensure!(
            size <= MAX && matches!(&h[12..15], b"IRE" | b"IRD") && b"OFDIS".contains(&h[15]),
            "Select Black 2 or White 2 (EN, FR, DE, IT, ES)."
        );
        h
    } else {
        let mut h = [0; 512];
        rom.rewind()?;
        rom.read_exact(&mut h)?;
        ensure!(
            &h[12..16] == r.code.as_bytes() && hash(rom, r.size)? == r.sha256,
            "Select the original {} ({}) ROM.",
            r.title,
            r.code
        );
        h
    };
    let fat = models::number(&header[0x48..]);
    let len = models::number(&header[0x4c..]);
    ensure!(
        fat >= 512
            && len > 0
            && len % 8 == 0
            && len <= 65536 * 8
            && fat as u64 + len as u64 <= size,
        "invalid NitroFS table"
    );
    rom.seek(SeekFrom::Start(fat as u64))?;
    let mut table = vec![0; len];
    rom.read_exact(&mut table)?;
    out.write_all(&((len / 8) as u32).to_le_bytes())?;
    let mut total = 0;
    for row in table.as_chunks::<8>().0 {
        let start = models::number(row);
        let end = models::number(&row[4..]);
        ensure!(
            start <= end && end as u64 <= size && (start == end || start >= 512),
            "invalid NitroFS range"
        );
        total += (end - start) as u64;
        ensure!(total <= size, "oversize NitroFS");
        out.write_all(&((end - start) as u32).to_le_bytes())?;
    }
    for row in table.as_chunks::<8>().0 {
        let start = models::number(row);
        let size = (models::number(&row[4..]) - start) as u64;
        if size != 0 {
            rom.seek(SeekFrom::Start(start as u64))?;
            ensure!(
                std::io::copy(&mut rom.take(size), out)? == size,
                "truncated ROM"
            );
        }
    }
    out.flush()?;
    Ok(())
}

#[cfg(target_os = "android")]
pub(super) fn open_rom(path: &str) -> Result<fs::File> {
    use std::os::fd::{FromRawFd, RawFd};
    if let Some(fd) = path.strip_prefix("/proc/self/fd/") {
        let fd: RawFd = fd.parse()?;
        ensure!(fd >= 0, "invalid document handle");
        // The SDL picker owns this descriptor until the next selection.
        let copy = unsafe { libc::fcntl(fd, libc::F_DUPFD_CLOEXEC, 0) };
        if copy < 0 {
            return Err(std::io::Error::last_os_error().into());
        }
        let mut file = unsafe { fs::File::from_raw_fd(copy) };
        // Duplicates share the picker’s file offset. Start each import at byte zero.
        file.rewind()?;
        return Ok(file);
    }
    Ok(fs::File::open(path)?)
}
#[cfg(not(target_os = "android"))]
pub(super) fn open_rom(path: &str) -> Result<fs::File> {
    Ok(fs::File::open(path)?)
}

pub(super) fn import(root: &Path, path: &str, r: &Rom) -> Result<()> {
    validate(std::slice::from_ref(r))?;
    let mut file = open_rom(path)?;
    let family = is_sequel(r);
    ensure!(
        family || file.metadata()?.len() == r.size,
        "Select the original {} ({}) ROM.",
        r.title,
        r.code
    );
    let dest = if family {
        SEQUEL_CACHE.to_owned()
    } else {
        filename(r)
    };
    let tmp = format!("{dest}.tmp");
    check_path(root, &tmp)?;
    check_path(root, &dest)?;
    fs::create_dir_all(root.join("roms"))?;
    let temp = root.join(tmp);
    let result = (|| -> Result<()> {
        copy_nitro(&mut file, r, &mut BufWriter::new(fs::File::create(&temp)?))?;
        let checksum = hash(&mut fs::File::open(&temp)?, MAX + (1 << 20))?;
        if family {
            ensure!(
                trainer_data(&read_member(&temp, 418)?).is_some(),
                "Incompatible Black 2 or White 2 trainer archive"
            );
            fs::OpenOptions::new()
                .append(true)
                .open(&temp)?
                .write_all(&hex::decode(checksum)?)?;
        } else {
            ensure!(checksum == r.cache_sha256, "wrong NitroFS checksum");
        }
        fs::rename(&temp, root.join(dest))?;
        Ok(())
    })();
    if result.is_err() {
        let _ = fs::remove_file(temp);
    }
    result
}

pub(super) fn input(root: &Path, list: &[Rom], name: &str) -> Result<Vec<u8>> {
    let (id, member) = name.split_once('/').context("expected rom/id/file")?;
    let r = list.iter().find(|r| r.id == id).context("undeclared ROM")?;
    let index = member.parse::<usize>()?;
    if is_sequel(r) {
        check_path(root, SEQUEL_CACHE)?;
        let path = root.join(SEQUEL_CACHE);
        if path.exists() {
            return read_member(&path, index);
        }
    }
    let path = filename(r);
    check_path(root, &path)?;
    read_member(&root.join(path), index)
}

fn read_member(path: &Path, index: usize) -> Result<Vec<u8>> {
    let mut file = fs::File::open(path)?;
    let mut n = [0; 4];
    file.read_exact(&mut n)?;
    let count = models::number(&n);
    ensure!(index < count && count <= 65536, "unknown NitroFS file");
    let mut lengths = vec![0; count * 4];
    file.read_exact(&mut lengths)?;
    let offset = 4
        + lengths.len() as u64
        + lengths[..index * 4]
            .as_chunks::<4>()
            .0
            .iter()
            .map(|b| models::number(b) as u64)
            .sum::<u64>();
    let size = models::number(&lengths[index * 4..]);
    ensure!(size <= generators::MAX, "oversize NitroFS input");
    file.seek(SeekFrom::Start(offset))?;
    let mut bytes = vec![0; size];
    file.read_exact(&mut bytes)?;
    Ok(bytes)
}

#[no_mangle]
unsafe extern "C" fn kanto_extra_import(
    root: *const c_char,
    path: *const c_char,
    request: *const c_char,
    out: *mut c_char,
    capacity: usize,
) -> i32 {
    let result = std::panic::catch_unwind(|| -> Result<()> {
        let r: Rom = serde_json::from_slice(CStr::from_ptr(request).to_bytes())?;
        import(
            Path::new(CStr::from_ptr(root).to_str()?),
            CStr::from_ptr(path).to_str()?,
            &r,
        )
    });
    let text = match result {
        Ok(Ok(())) => return 0,
        Ok(Err(e)) => format!("{e:#}"),
        Err(_) => "Import failed.".to_owned(),
    };
    if capacity > 0 {
        let n = text.len().min(capacity - 1);
        std::ptr::copy_nonoverlapping(text.as_ptr(), out.cast(), n);
        *out.add(n) = 0;
    }
    1
}

#[cfg(test)]
mod tests {
    use super::*;
    use ring::signature::{Ed25519KeyPair, KeyPair};
    use serde_json::json;

    fn fixture(root: &Path, id: &str, code: &str) -> Result<(Rom, String)> {
        let mut bytes = vec![0; 1024];
        bytes[12..16].copy_from_slice(code.as_bytes());
        bytes[72..76].copy_from_slice(&512u32.to_le_bytes());
        bytes[76..80].copy_from_slice(&16u32.to_le_bytes());
        for (i, n) in [800u32, 803, 700, 704].iter().enumerate() {
            bytes[512 + i * 4..516 + i * 4].copy_from_slice(&n.to_le_bytes());
        }
        bytes[800..803].copy_from_slice(b"abc");
        bytes[700..704].copy_from_slice(code.as_bytes());
        let path = root.join(format!("{id}.nds"));
        fs::write(&path, &bytes)?;
        let mut packed = vec![2, 0, 0, 0, 3, 0, 0, 0, 4, 0, 0, 0];
        packed.extend(b"abc");
        packed.extend(code.as_bytes());
        Ok((
            Rom {
                id: id.into(),
                title: format!("Test {id}"),
                code: code.into(),
                size: 1024,
                sha256: generators::hash(&bytes),
                cache_sha256: generators::hash(&packed),
            },
            path.to_str().unwrap().into(),
        ))
    }

    #[test]
    fn required_imports_and_cache_integrity() -> Result<()> {
        let temp = tempfile::tempdir()?;
        let root = temp.path();
        let (one, a) = fixture(root, "one", "XXXX")?;
        let (two, b) = fixture(root, "two", "YYYY")?;
        let list = [one.clone(), two.clone()];
        validate(&list)?;
        assert!(validate(&[one.clone(), one.clone()]).is_err());
        assert!(require(root, &list).unwrap_err().is::<Missing>());
        assert!(import(root, &b, &one).is_err());
        let mut invalid = one.clone();
        invalid.cache_sha256 = "00".repeat(32);
        assert!(import(root, &a, &invalid).is_err());
        assert!(!root.join(filename(&one)).exists());
        import(root, &a, &one)?;
        assert!(require(root, &list)
            .unwrap_err()
            .to_string()
            .contains("YYYY"));
        import(root, &b, &two)?;
        fs::remove_file(a)?;
        fs::remove_file(b)?;
        require(root, &list)?;
        assert_eq!(input(root, &list, "one/0")?, b"abc");
        assert_eq!(input(root, &list, "two/1")?, b"YYYY");
        assert!(input(root, &list, "one/2").is_err());
        assert!(input(root, &list, "undeclared/0").is_err());
        fs::write(root.join(filename(&two)), b"damaged")?;
        assert!(require(root, &list).unwrap_err().is::<Missing>());
        Ok(())
    }

    #[test]
    fn signed_update_blocks_offline_until_imported() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let root = tmp.path();
        fs::create_dir(root.join("tools"))?;
        let (rom, path) = fixture(root, "demo", "TEST")?;
        let key = Ed25519KeyPair::from_seed_unchecked(&[9; 32]).unwrap();
        let signed = |revision, roms: Vec<Rom>| {
            let release = json!({"format":3,"platform":"all","min_engine":4,"api":7,"revision":revision,"roms":roms,
                "mods":["demo"],"packages":{"demo":{"files":["mods/demo/eidos_mod.json"],"size":1,"sha256":"00".repeat(32)}}});
            let signature = hex::encode(key.sign(&serde_json::to_vec(&release).unwrap()).as_ref());
            serde_json::to_vec(&json!({"release":release,"signature":signature})).unwrap()
        };
        let old = signed(1, vec![]);
        fs::write(root.join(STATE), &old)?;
        let serve = |raw: Vec<u8>| -> Result<Channel> {
            let server = std::net::TcpListener::bind("127.0.0.1:0")?;
            let url = format!("http://{}", server.local_addr()?);
            std::thread::spawn(move || {
                let (mut client, _) = server.accept().unwrap();
                let mut buf = [0; 4096];
                let _ = client.read(&mut buf);
                write!(
                    client,
                    "HTTP/1.1 200 OK\r\nConnection: close\r\nContent-Length: {}\r\n\r\n",
                    raw.len()
                )
                .unwrap();
                client.write_all(&raw).unwrap();
            });
            Ok(Channel {
                url,
                key: hex::encode(key.public_key().as_ref()),
            })
        };
        let next = signed(2, vec![rom.clone()]);
        // The pre-6 bootstrap stored the entire response as installed state.
        // On restart we must still request the ROM before committing revision 2.
        let mut envelope: serde_json::Value = serde_json::from_slice(&old)?;
        envelope["engine6"] = serde_json::from_slice(&next)?;
        let combined = serde_json::to_vec(&envelope)?;
        fs::write(root.join(STATE), &combined)?;
        let check = |channel: &Channel| sync(root, channel, false, &|| {}, 1);
        let remote = serve(combined.clone())?;
        let request = check(&remote).err().unwrap().downcast::<Missing>()?;
        assert!(request.0.starts_with("Test demo (TEST)\ndemo\n"));
        assert_eq!(fs::read(root.join(STATE))?, combined);
        assert!(check(&remote).err().unwrap().is::<Missing>());
        assert!(check(&serve(old)?).err().unwrap().is::<Missing>());
        import(root, &path, &rom)?;
        assert_eq!(check(&serve(combined)?)?.revision, 2);
        assert_eq!(fs::read(root.join(STATE))?, next);
        assert!(!root.join(WAITING).exists());
        assert_eq!(check(&remote)?.revision, 2);
        fs::remove_file(root.join(filename(&rom)))?;
        assert!(check(&remote).err().unwrap().is::<Missing>());
        Ok(())
    }
}
