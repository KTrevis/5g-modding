//! Windows keeps the running executable mapped. A copy of the currently
//! installed bootstrap applies the signed package after the parent exits.
#[cfg(any(windows, test))]
use super::*;

pub(super) const PENDING: &str = "tools/bootstrap-next.zip";

#[cfg(any(windows, test))]
fn apply(root: &Path) -> Result<()> {
    for name in [
        PENDING,
        STATE,
        "tools/channel.json",
        "eidos.exe",
        "tools/bootstrap-previous.exe",
        "tools/bootstrap-stage",
    ] {
        check_path(root, name)?;
    }
    let pending = root.join(PENDING);
    let channel: Channel = serde_json::from_slice(&fs::read(root.join("tools/channel.json"))?)?;
    let state = verify(
        &fs::read(root.join(STATE))?,
        &hex::decode(channel.key)?,
        true,
    )?;
    let package = state.windows_bootstrap.context("no signed bootstrap")?;
    ensure!(
        pending.metadata()?.len() == package.size,
        "invalid bootstrap size"
    );
    let stage = root.join("tools/bootstrap-stage");
    fs::create_dir_all(&stage)?;
    check_path(&stage, "eidos.exe")?;
    stage_package(&stage, &package, fs::read(&pending)?)?;
    let candidate = stage.join("eidos.exe");
    let mut magic = [0; 2];
    fs::File::open(&candidate)?.read_exact(&mut magic)?;
    ensure!(&magic == b"MZ", "invalid Windows executable");
    let installed = root.join("eidos.exe");
    fs::copy(&installed, root.join("tools/bootstrap-previous.exe"))?;
    // Same volume, old executable stays in place if replacement fails.
    fs::rename(candidate, installed)?;
    fs::remove_file(pending)?;
    let _ = fs::remove_dir(stage);
    Ok(())
}

#[cfg(windows)]
#[no_mangle]
pub extern "C" fn kanto_bootstrap_apply() -> i32 {
    match std::panic::catch_unwind(|| apply(Path::new("."))) {
        Ok(Ok(())) => 0,
        Ok(Err(err)) => {
            let _ = fs::write("tools/bootstrap.log", format!("{err:#}"));
            1
        }
        Err(_) => 1,
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use ring::signature::{Ed25519KeyPair, KeyPair};
    use serde_json::json;
    use std::io::Write;
    #[test]
    fn reverify_after_exit_and_keep_backup() -> Result<()> {
        let temp = tempfile::tempdir()?;
        let root = temp.path();
        fs::create_dir(root.join("tools"))?;
        let key = Ed25519KeyPair::from_seed_unchecked(&[12; 32]).unwrap();
        fs::write(
            root.join("tools/channel.json"),
            json!({"url":"https://example.test","key":hex::encode(key.public_key().as_ref())})
                .to_string(),
        )?;
        let mut zip = zip::ZipWriter::new(Cursor::new(Vec::new()));
        zip.start_file("eidos.exe", zip::write::SimpleFileOptions::default())?;
        zip.write_all(b"MZnew")?;
        let bytes = zip.finish()?.into_inner();
        let data = json!({"format":3,"platform":"all","min_engine":1,"api":7,"revision":42,
            "mods":["demo"],"packages":{
                "demo":{"size":1,"sha256":"aa".repeat(32),"files":["mods/demo/eidos_mod.json"]},
                "engine":{"engine_version":2,"size":1,"sha256":"bb".repeat(32),"files":["SDL3.dll","game.exe"]}},
            "windows_bootstrap":{"files":["eidos.exe"],"size":bytes.len(),"sha256":hex::encode(digest::digest(&digest::SHA256,&bytes))}});
        let signature = hex::encode(key.sign(&serde_json::to_vec(&data)?).as_ref());
        fs::write(
            root.join(STATE),
            json!({"release":data,"signature":signature}).to_string(),
        )?;
        fs::write(root.join("eidos.exe"), b"MZold")?;
        fs::write(root.join(PENDING), vec![0; bytes.len()])?;
        assert!(apply(root).is_err());
        assert_eq!(fs::read(root.join("eidos.exe"))?, b"MZold");
        fs::write(root.join(PENDING), bytes)?;
        apply(root)?;
        assert_eq!(fs::read(root.join("eidos.exe"))?, b"MZnew");
        assert_eq!(
            fs::read(root.join("tools/bootstrap-previous.exe"))?,
            b"MZold"
        );
        assert!(!root.join(PENDING).exists());
        Ok(())
    }
}
