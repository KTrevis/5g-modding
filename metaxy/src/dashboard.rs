//! Aggregate Kanto presence and live multiplayer sessions.
use axum::{
    extract::{
        ws::{Message, WebSocketUpgrade},
        State,
    },
    http::{header, HeaderMap, StatusCode},
    middleware,
    response::{IntoResponse, Response},
    routing::get,
    Json, Router,
};
use serde::{Deserialize, Serialize};
use std::{
    collections::VecDeque,
    fs,
    path::PathBuf,
    sync::{Arc, Mutex},
    time::Duration,
};
use tokio::{net::TcpListener, sync::watch};

// Public numbers are independent of join codes and never written to disk.
pub(crate) fn lobby_id() -> u64 {
    use std::sync::atomic::{AtomicU64, Ordering};
    static NEXT: AtomicU64 = AtomicU64::new(1);
    NEXT.fetch_add(1, Ordering::Relaxed)
}

#[derive(Serialize)]
pub(crate) struct Lobby {
    pub id: u64,
    pub uptime: u64,
    pub players: Vec<Player>,
}

#[derive(Serialize)]
pub(crate) struct Player {
    pub name: String,
    pub zone: Option<u32>,
}

async fn lobbies(State(shared): State<Arc<crate::server::Shared>>) -> impl IntoResponse {
    let mut rows = shared.lobbies();
    rows.sort_unstable_by_key(|row| row.id);
    ([(header::CACHE_CONTROL, "no-store")], Json(rows))
}

#[derive(Default, Serialize, Deserialize)]
struct Records {
    #[serde(skip)]
    online: usize,
    day: i64,
    peak_today: usize,
    peak_all_time: usize,
    history: VecDeque<(i64, usize)>,
}

fn now() -> i64 {
    time::OffsetDateTime::now_utc().unix_timestamp()
}

impl Records {
    fn update(&mut self, ts: i64) {
        let day = ts.div_euclid(86400);
        if self.day != day {
            self.day = day;
            self.peak_today = 0;
        }
        self.peak_today = self.peak_today.max(self.online);
        self.peak_all_time = self.peak_all_time.max(self.online);
    }

    fn record(&mut self, ts: i64) {
        self.update(ts);
        self.history.retain(|&(t, _)| t > ts - 86400 && t < ts);
        self.history.push_back((ts, self.online));
    }
}

#[derive(Clone)]
pub struct Stats {
    data: Arc<Mutex<Records>>,
    path: Option<PathBuf>,
}

pub struct Presence(Stats);
impl Drop for Presence {
    fn drop(&mut self) {
        let mut r = self.0.data.lock().unwrap();
        r.update(now());
        r.online -= 1;
    }
}

impl Stats {
    pub fn load(file: &str) -> Result<Self, String> {
        let path = (!file.is_empty()).then(|| PathBuf::from(file));
        let mut data = Records::default();
        if let Some(p) = &path {
            match fs::read(p) {
                Ok(bytes) => {
                    data = serde_json::from_slice(&bytes).map_err(|e| format!("{file}: {e}"))?
                }
                Err(e) if e.kind() == std::io::ErrorKind::NotFound => (),
                Err(e) => return Err(format!("{file}: {e}")),
            }
        }
        data.record(now());
        Ok(Self {
            data: Arc::new(Mutex::new(data)),
            path,
        })
    }

    pub fn join(&self) -> Presence {
        let mut r = self.data.lock().unwrap();
        r.online += 1;
        r.update(now());
        Presence(self.clone())
    }

    fn save(&self) -> std::io::Result<()> {
        if let Some(path) = &self.path {
            let mut tmp = path.as_os_str().to_owned();
            tmp.push(".tmp");
            let bytes = serde_json::to_vec(&*self.data.lock().unwrap())?;
            fs::write(&tmp, bytes)?;
            fs::rename(tmp, path)?;
        }
        Ok(())
    }

    pub async fn sample(self, mut stop: watch::Receiver<bool>) {
        loop {
            let stopping = tokio::select! {
                _ = stop.changed() => true,
                _ = tokio::time::sleep(Duration::from_secs(300)) => false,
            };
            self.data.lock().unwrap().record(now());
            let stats = self.clone();
            if let Ok(Err(e)) = tokio::task::spawn_blocking(move || stats.save()).await {
                tracing::warn!(error = %e, "cannot save dashboard history");
            }
            if stopping {
                break;
            }
        }
    }
}

async fn summary(State(stats): State<Stats>) -> Json<serde_json::Value> {
    let mut r = stats.data.lock().unwrap();
    r.update(now());
    Json(
        serde_json::json!({"online":r.online,"peak_today":r.peak_today,"peak_all_time":r.peak_all_time}),
    )
}

async fn history(State(stats): State<Stats>) -> Json<VecDeque<(i64, usize)>> {
    Json(stats.data.lock().unwrap().history.clone())
}

const WIKI: &str = "https://k5-wiki.pages.dev";

// Browsers cannot use the native relay socket. Their WebSocket stack
// answers pings even when a background tab throttles JavaScript timers.
async fn presence(
    State(stats): State<Stats>,
    headers: HeaderMap,
    ws: WebSocketUpgrade,
) -> Response {
    if headers.get(header::ORIGIN).and_then(|v| v.to_str().ok()) != Some(WIKI) {
        return StatusCode::FORBIDDEN.into_response();
    }
    ws.max_frame_size(128)
        .max_message_size(128)
        .on_upgrade(move |mut socket| async move {
            let _session = stats.join();
            let period = Duration::from_secs(30);
            loop {
                let deadline = tokio::time::Instant::now() + period;
                let heartbeat = async {
                    socket.send(Message::Ping(Default::default())).await.ok()?;
                    match socket.recv().await? {
                        Ok(Message::Pong(data)) if data.is_empty() => Some(()),
                        _ => None,
                    }
                };
                if !matches!(
                    tokio::time::timeout_at(deadline, heartbeat).await,
                    Ok(Some(()))
                ) {
                    break;
                }
                tokio::select! {
                    _ = socket.recv() => break,
                    _ = tokio::time::sleep_until(deadline) => (),
                }
            }
        })
}

async fn relay(
    State(shared): State<Arc<crate::server::Shared>>,
    axum::extract::ConnectInfo(peer): axum::extract::ConnectInfo<std::net::SocketAddr>,
    headers: HeaderMap,
    ws: WebSocketUpgrade,
) -> Response {
    if headers
        .get(header::ORIGIN)
        .is_some_and(|origin| origin != WIKI)
    {
        return StatusCode::FORBIDDEN.into_response();
    }
    // Caddy overwrites this field. Trust it only on the private proxy listener.
    let ip = headers
        .get("x-k5-client-ip")
        .filter(|_| shared.trust_proxy())
        .and_then(|v| v.to_str().ok()?.parse().ok())
        .unwrap_or(peer.ip());
    ws.max_frame_size(65536)
        .max_message_size(65536)
        .on_upgrade(move |socket| crate::server::websocket(shared, ip, socket))
}

pub async fn serve(
    listener: TcpListener,
    stats: Stats,
    shared: Arc<crate::server::Shared>,
    mut stop: watch::Receiver<bool>,
) {
    let app = Router::new()
        .route("/presence", get(presence))
        .route("/stats", get(summary))
        .route("/stats/history", get(history))
        .with_state(stats)
        .merge(
            Router::new()
                .route("/stats/lobbies", get(lobbies))
                .with_state(shared.clone()),
        )
        .layer(middleware::map_response(
            |mut response: Response| async move {
                response.headers_mut().insert(
                    header::ACCESS_CONTROL_ALLOW_ORIGIN,
                    header::HeaderValue::from_static(WIKI),
                );
                response
            },
        ))
        .merge(Router::new().route("/relay", get(relay)).with_state(shared));
    tokio::select! {
        _ = stop.changed() => (),
        Err(e) = axum::serve(listener, app.into_make_service_with_connect_info::<std::net::SocketAddr>()) => tracing::error!(error = %e, "dashboard stopped"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn midnight_preserves_active_sessions_and_prunes_old_samples() {
        let mut r = Records {
            online: 5,
            ..Records::default()
        };
        r.record(0);
        r.online = 2;
        r.record(86399);
        r.record(86400);
        assert_eq!(r.peak_today, 2);
        assert_eq!(r.peak_all_time, 5);
        assert_eq!(r.history, [(86399, 2), (86400, 2)]);
    }
}
