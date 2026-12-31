//! Nonblocking byte-stream interface for the native Wasm host.
//! The network thread owns DNS, TLS and the WebSocket. The game thread
//! owns the handle and may release it while a connection is pending.
use futures_util::{SinkExt, StreamExt};
use std::{
    collections::VecDeque,
    sync::{Arc, Mutex},
    time::Duration,
};
use tokio::{sync::mpsc, time::timeout};
use tokio_tungstenite::{
    connect_async_with_config,
    tungstenite::{protocol::WebSocketConfig, Message},
};

pub(crate) const URL: &str = "wss://k5-dashboard.nikev.fr/relay";
const LIMIT: usize = 2 * 1024 * 1024;
const WAIT: Duration = Duration::from_secs(8);

#[derive(Default)]
struct State {
    connected: bool,
    closed: bool,
    incoming: VecDeque<u8>,
}

pub struct Relay {
    shared: Arc<Mutex<State>>,
    tx: mpsc::Sender<Vec<u8>>,
}

async fn pump(url: &str, state: &Mutex<State>, mut rx: mpsc::Receiver<Vec<u8>>) {
    let config = WebSocketConfig::default()
        .max_message_size(Some(65536))
        .max_frame_size(Some(65536));
    let connect = connect_async_with_config(url, Some(config), true);
    let Ok(Ok((mut socket, _))) = timeout(WAIT, connect).await else {
        return;
    };
    state.lock().unwrap().connected = true;
    loop {
        tokio::select! {
            data = rx.recv() => {
                let Some(data) = data else {
                    let _ = timeout(WAIT, socket.close(None)).await;
                    return;
                };
                if !matches!(timeout(WAIT, socket.send(Message::Binary(data.into()))).await, Ok(Ok(()))) {
                    return;
                }
            }
            msg = socket.next() => match msg {
                Some(Ok(Message::Binary(bytes))) => {
                    let mut state = state.lock().unwrap();
                    if state.incoming.len() + bytes.len() > LIMIT { return; }
                    state.incoming.extend(bytes);
                }
                Some(Ok(Message::Ping(_) | Message::Pong(_))) => (),
                _ => return,
            }
        }
    }
}

fn open(url: String) -> Option<Box<Relay>> {
    let (tx, rx) = mpsc::channel(128);
    let shared = Arc::new(Mutex::new(State::default()));
    let state = shared.clone();
    std::thread::Builder::new()
        .name("K5 relay".into())
        .spawn(move || {
            if let Ok(rt) = tokio::runtime::Builder::new_current_thread()
                .enable_all()
                .build()
            {
                rt.block_on(pump(&url, &state, rx));
            }
            state.lock().unwrap().closed = true;
        })
        .ok()?;
    Some(Box::new(Relay { shared, tx }))
}

#[no_mangle]
pub extern "C" fn kanto_relay_open() -> *mut Relay {
    open(URL.into()).map_or(std::ptr::null_mut(), Box::into_raw)
}

// The C host only passes live handles, and owns the Wasm buffer for each call.
#[no_mangle]
pub extern "C" fn kanto_relay_poll(relay: &Relay, write: i32) -> i32 {
    let state = relay.shared.lock().unwrap();
    i32::from(
        state.closed
            || if write != 0 {
                state.connected && relay.tx.capacity() > 0
            } else {
                !state.incoming.is_empty()
            },
    )
}

#[no_mangle]
pub extern "C" fn kanto_relay_error(relay: &Relay) -> i32 {
    let state = relay.shared.lock().unwrap();
    i32::from(!state.connected || state.closed)
}

#[no_mangle]
pub unsafe extern "C" fn kanto_relay_send(relay: &Relay, data: *const u8, len: u32) -> i32 {
    let n = len.min(16384);
    let bytes = std::slice::from_raw_parts(data, n as usize);
    match relay.tx.try_send(bytes.to_vec()) {
        Ok(()) => n as i32,
        Err(mpsc::error::TrySendError::Full(_)) => -2,
        Err(_) => -1,
    }
}

#[no_mangle]
pub unsafe extern "C" fn kanto_relay_recv(relay: &Relay, data: *mut u8, len: u32) -> i32 {
    let mut state = relay.shared.lock().unwrap();
    if state.incoming.is_empty() {
        return if state.closed { 0 } else { -2 };
    }
    let n = state.incoming.len().min(len as usize);
    let dest = std::slice::from_raw_parts_mut(data, n);
    std::io::Read::read(&mut state.incoming, dest).unwrap_or(0) as i32
}

#[no_mangle]
pub unsafe extern "C" fn kanto_relay_close(relay: *mut Relay) {
    drop(Box::from_raw(relay));
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{net::TcpListener, time::Instant};

    fn ready(r: &Relay, write: i32) {
        let start = Instant::now();
        while kanto_relay_poll(r, write) == 0 {
            assert!(
                start.elapsed() < WAIT,
                "expected relay readiness, observed pending"
            );
            std::thread::yield_now();
        }
    }

    fn exchange(r: &Relay, request: &[u8], reply: &[u8]) {
        ready(r, 1);
        assert_eq!(kanto_relay_error(r), 0);
        unsafe {
            assert_eq!(
                kanto_relay_send(r, request.as_ptr(), request.len() as u32),
                request.len() as i32
            );
            for expected in reply {
                ready(r, 0);
                let mut byte = 0;
                assert_eq!(kanto_relay_recv(r, &mut byte, 1), 1);
                assert_eq!(&byte, expected);
            }
        }
    }

    #[test]
    fn host_reads_partial_websocket_messages() {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let relay = open(format!("ws://{}/relay", listener.local_addr().unwrap())).unwrap();
        let peer = std::thread::spawn(move || {
            let (stream, _) = listener.accept().unwrap();
            stream.set_read_timeout(Some(WAIT)).unwrap();
            let mut socket = tokio_tungstenite::tungstenite::accept(stream).unwrap();
            let request = socket.read().unwrap();
            assert_eq!(request.into_data(), &b"Y 8\nk5-net/1"[..]);
            socket.send(Message::binary(b"Y 2\n".to_vec())).unwrap();
            socket.send(Message::binary(b"ok".to_vec())).unwrap();
        });
        exchange(&relay, b"Y 8\nk5-net/1", b"Y 2\nok");
        peer.join().unwrap();
    }

    #[test]
    #[ignore = "requires a deployed K5 relay"]
    fn production_lookup() {
        exchange(
            &open(URL.to_owned()).unwrap(),
            b"C 10\nk5-net/1 ?",
            b"C 4\nnone",
        );
    }
}
