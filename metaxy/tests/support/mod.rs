use std::time::Duration;
use tokio::time::sleep;

pub async fn wait_state<T: PartialEq + std::fmt::Debug>(
    label: &str,
    expected: T,
    read: impl Fn() -> T,
) {
    let end = tokio::time::Instant::now() + Duration::from_secs(10);
    loop {
        let actual = read();
        if actual == expected {
            return;
        }
        assert!(
            tokio::time::Instant::now() < end,
            "{label}: expected {expected:?}, got {actual:?}"
        );
        sleep(Duration::from_millis(10)).await;
    }
}

/// Captured log output.
#[derive(Clone, Default)]
pub struct LogBuf(std::sync::Arc<std::sync::Mutex<Vec<u8>>>);

impl std::io::Write for LogBuf {
    fn write(&mut self, b: &[u8]) -> std::io::Result<usize> {
        self.0.lock().unwrap().extend_from_slice(b);
        Ok(b.len())
    }
    fn flush(&mut self) -> std::io::Result<()> {
        Ok(())
    }
}

impl LogBuf {
    pub fn text(&self) -> String {
        String::from_utf8(self.0.lock().unwrap().clone()).unwrap()
    }
}

/// Capture events at the default production level.
pub fn capture(json: bool) -> (LogBuf, tracing::subscriber::DefaultGuard) {
    // Keep callsites enabled when another test reaches them first on a
    // thread without a capture subscriber.
    static INIT: std::sync::Once = std::sync::Once::new();
    INIT.call_once(|| {
        let sink = metaxy::logging::subscriber("info", false, std::io::sink).unwrap();
        tracing::subscriber::set_global_default(sink).unwrap();
    });
    let buf = LogBuf::default();
    let b = buf.clone();
    let sub = metaxy::logging::subscriber("info", json, move || b.clone()).unwrap();
    (buf, tracing::subscriber::set_default(sub))
}
