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
