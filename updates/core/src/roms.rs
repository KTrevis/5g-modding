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

fn filename(r: &Rom) -> String {
    format!("roms/{}.nitro", r.sha256)
}

fn hash(file: &mut fs::File, max: u64) -> Result<String> {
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

pub(super) fn require(root: &Path, list: &[Rom]) -> Result<()> {
    for r in list {
        let path = filename(r);
        check_path(root, &path)?;
        if !fs::File::open(root.join(path))
            .is_ok_and(|mut f| hash(&mut f, MAX + (1 << 20)).is_ok_and(|h| h == r.cache_sha256))
        {
            return Err(Missing(format!(
                "{} ({})\n{}\n{}",
                r.title,
                r.code,
                r.id,
                serde_json::to_string(r)?
            ))
            .into());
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
    let mut header = [0; 512];
    rom.rewind()?;
    rom.read_exact(&mut header)?;
    ensure!(
        &header[12..16] == r.code.as_bytes() && hash(rom, r.size)? == r.sha256,
        "Select the original {} ({}) ROM.",
        r.title,
        r.code
    );
    let fat = models::number(&header[0x48..]);
    let len = models::number(&header[0x4c..]);
    ensure!(
        fat >= 512
            && len > 0
            && len % 8 == 0
            && len <= 65536 * 8
            && fat as u64 + len as u64 <= r.size,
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
            start <= end && end as u64 <= r.size && (start == end || start >= 512),
            "invalid NitroFS range"
        );
        total += (end - start) as u64;
        ensure!(total <= r.size, "oversize NitroFS");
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
    ensure!(
        file.metadata()?.len() == r.size,
        "Select the original {} ({}) ROM.",
        r.title,
        r.code
    );
    let dest = filename(r);
    let tmp = format!("{dest}.tmp");
    check_path(root, &tmp)?;
    check_path(root, &dest)?;
    fs::create_dir_all(root.join("roms"))?;
    let temp = root.join(tmp);
    let result = (|| -> Result<()> {
        copy_nitro(&mut file, r, &mut BufWriter::new(fs::File::create(&temp)?))?;
        ensure!(
            hash(&mut fs::File::open(&temp)?, MAX + (1 << 20))? == r.cache_sha256,
            "wrong NitroFS checksum"
        );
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
    let path = filename(r);
    check_path(root, &path)?;
    let mut file = fs::File::open(root.join(path))?;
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
        let check = |channel: &Channel| sync(root, channel, false, &|| {}, 1);
        let remote = serve(next.clone())?;
        let request = check(&remote).err().unwrap().downcast::<Missing>()?;
        assert!(request.0.starts_with("Test demo (TEST)\ndemo\n"));
        assert_eq!(fs::read(root.join(STATE))?, old);
        assert!(check(&remote).err().unwrap().is::<Missing>());
        assert!(check(&serve(old)?).err().unwrap().is::<Missing>());
        import(root, &path, &rom)?;
        assert_eq!(check(&serve(next)?)?.revision, 2);
        assert!(!root.join(WAITING).exists());
        assert_eq!(check(&remote)?.revision, 2);
        fs::remove_file(root.join(filename(&rom)))?;
        assert!(check(&remote).err().unwrap().is::<Missing>());
        Ok(())
    }
}
