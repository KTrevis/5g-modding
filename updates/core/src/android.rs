//! The server signs the archive. Android independently enforces the APK identity.
use super::*;

#[derive(Deserialize)]
pub(super) struct Android {
    pub version: i32,
    pub certificate: String,
    #[serde(flatten)]
    pub package: Package,
}

impl Android {
    pub fn validate(&self) -> Result<()> {
        ensure!(
            self.version > 0
                && self.version <= 2_100_000_000
                && self.package.files == ["Kanto.apk"]
                && (1..=LIMIT).contains(&self.package.size)
                && [&self.certificate, &self.package.sha256]
                    .iter()
                    .all(|v| v.len() == 64 && v.bytes().all(|c| c.is_ascii_hexdigit())),
            "invalid Android update"
        );
        Ok(())
    }

    // Only the private app cache is exposed to the Android installer. Recheck
    // the signed archive on every retry, including after a cancelled prompt.
    #[cfg(any(target_os = "android", test))]
    fn prepare(&self, cache: &Path, fetch: impl FnOnce() -> Result<Vec<u8>>) -> Result<()> {
        self.validate()?;
        fs::create_dir_all(cache)?;
        let archive = cache.join("package.zip");
        let bytes = if archive
            .metadata()
            .is_ok_and(|m| m.len() == self.package.size)
        {
            fs::read(&archive)
                .ok()
                .filter(|b| validate_package(&self.package, b).is_ok())
        } else {
            None
        };
        let bytes = match bytes {
            Some(bytes) => bytes,
            None => {
                let bytes = fetch()?;
                validate_package(&self.package, &bytes)?;
                fs::write(&archive, &bytes)?;
                bytes
            }
        };
        let stage = cache.join("stage");
        stage_package(&stage, &self.package, bytes)?;
        fs::rename(stage.join("Kanto.apk"), cache.join("Kanto.apk"))?;
        Ok(())
    }
}

#[cfg(target_os = "android")]
pub(super) fn refresh(channel: &Channel, data: &Release, updating: &dyn Fn()) -> Result<()> {
    extern "C" {
        fn kanto_android_build(cert: *const c_char) -> i32;
        fn kanto_android_dir() -> *const c_char;
        fn kanto_android_offer(version: i32) -> i32;
    }
    let Some(app) = &data.android else {
        return Ok(());
    };
    let cert = std::ffi::CString::new(app.certificate.as_str())?;
    let installed = unsafe { kanto_android_build(cert.as_ptr()) };
    ensure!(
        installed > 0,
        "Android signing certificate mismatch or version unavailable"
    );
    let dir = unsafe { kanto_android_dir() };
    ensure!(!dir.is_null(), "missing Android private directory");
    let cache = Path::new(unsafe { CStr::from_ptr(dir) }.to_str()?).join("kanto-update");
    if app.version <= installed {
        let _ = fs::remove_dir_all(cache);
        return Ok(());
    }
    updating();
    app.prepare(&cache, || {
        let url = format!(
            "{}/{}.zip",
            channel.url.trim_end_matches('/'),
            app.package.sha256
        );
        let agent = ureq::AgentBuilder::new().redirects(0).build();
        get(
            &agent,
            &url,
            app.package.size,
            30 + app.package.size / 50_000,
        )
    })?;
    ensure!(
        unsafe { kanto_android_offer(app.version) } == 1,
        "invalid Android application"
    );
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::io::Write;
    #[test]
    fn only_verified_android_packages_are_offered() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let mut zip = zip::ZipWriter::new(Cursor::new(Vec::new()));
        zip.start_file("Kanto.apk", zip::write::SimpleFileOptions::default())?;
        zip.write_all(b"apk")?;
        let bytes = zip.finish()?.into_inner();
        let mut app: Android = serde_json::from_value(serde_json::json!({
            "version":301, "certificate":"aa".repeat(32), "files":["Kanto.apk"],
            "size":bytes.len(),"sha256":hex::encode(digest::digest(&digest::SHA256,&bytes))
        }))?;
        assert!(app
            .prepare(tmp.path(), || Ok(vec![0; bytes.len()]))
            .is_err());
        assert!(!tmp.path().join("Kanto.apk").exists());
        app.prepare(tmp.path(), || Ok(bytes.clone()))?;
        fs::write(tmp.path().join("Kanto.apk"), b"bad")?;
        app.prepare(tmp.path(), || panic!("duplicate download"))?;
        assert_eq!(fs::read(tmp.path().join("Kanto.apk"))?, b"apk");
        app.package.files[0] = "../other".into();
        assert!(app.prepare(tmp.path(), || unreachable!()).is_err());
        Ok(())
    }
}
