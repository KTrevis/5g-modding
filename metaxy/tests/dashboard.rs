use metaxy::{Config, Server};
use serde_json::Value;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpStream,
    time::{timeout, Duration},
};

async fn get(server: &Server, path: &str) -> String {
    let mut stream = TcpStream::connect(server.dashboard_addr.unwrap())
        .await
        .unwrap();
    stream
        .write_all(
            format!("GET {path} HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n")
                .as_bytes(),
        )
        .await
        .unwrap();
    let mut response = String::new();
    stream.read_to_string(&mut response).await.unwrap();
    if path == "/" {
        assert!(response.starts_with("HTTP/1.1 404"), "{response}");
    } else {
        assert!(response.starts_with("HTTP/1.1 200"), "{response}");
        assert!(response
            .to_lowercase()
            .contains("access-control-allow-origin: https://k5-wiki.pages.dev\r\n"));
    }
    response.split_once("\r\n\r\n").unwrap().1.to_owned()
}

async fn expect(server: &Server, online: usize) -> Value {
    let mut last = Value::Null;
    timeout(Duration::from_secs(3), async {
        loop {
            last = serde_json::from_str(&get(server, "/stats").await).unwrap();
            if last["online"] == online {
                break;
            }
            tokio::task::yield_now().await;
        }
    })
    .await
    .unwrap_or_else(|_| panic!("expected {online} online, observed {last}"));
    last
}

async fn send(stream: &mut TcpStream, data: &[u8]) {
    stream.write_all(data).await.unwrap();
    let mut ack = [0; 6];
    timeout(Duration::from_secs(2), stream.read_exact(&mut ack))
        .await
        .unwrap()
        .unwrap();
    assert_eq!(&ack, b"Y 2\nok");
}

fn config() -> Config {
    Config {
        bind: "127.0.0.1".into(),
        port: 0,
        dashboard: "127.0.0.1:0".into(),
        events: String::new(),
        ..Config::default()
    }
}

#[tokio::test]
async fn counts_only_presence_and_restores_records() {
    let dir = tempfile::tempdir().unwrap();
    let cfg = Config {
        stats_file: dir.path().join("stats.json").display().to_string(),
        ..config()
    };
    let server = Server::start(cfg.clone()).await.unwrap();
    let addr = server.addr.unwrap();
    let mut first = TcpStream::connect(addr).await.unwrap();
    let mut second = TcpStream::connect(addr).await.unwrap();
    expect(&server, 0).await;
    send(&mut first, b"Y 8\nk5-net/1").await;
    send(&mut first, b"K 0\n").await;
    expect(&server, 1).await;
    send(&mut second, b"Y 8\nk5-net/1").await;
    expect(&server, 2).await;
    drop(second);
    expect(&server, 1).await;
    first.write_all(b"Y 8\nk5-net/1").await.unwrap();
    let mut err = [0; 2];
    first.read_exact(&mut err).await.unwrap();
    assert_eq!(&err, b"E ");
    drop(first);
    assert_eq!(expect(&server, 0).await["peak_today"], 2);
    server.shutdown().await;
    let server = Server::start(cfg).await.unwrap();
    assert_eq!(expect(&server, 0).await["peak_all_time"], 2);
    assert!(get(&server, "/").await.is_empty());
    let samples: Vec<(i64, usize)> =
        serde_json::from_str(&get(&server, "/stats/history").await).unwrap();
    assert_eq!(samples.last().unwrap().1, 0);
    server.shutdown().await;
}

#[tokio::test]
async fn silent_client_expires() {
    let server = Server::start(Config {
        idle_ms: 500,
        ..config()
    })
    .await
    .unwrap();
    let mut client = TcpStream::connect(server.addr.unwrap()).await.unwrap();
    send(&mut client, b"Y 8\nk5-net/1").await;
    expect(&server, 1).await;
    expect(&server, 0).await;
    drop(client);
    server.shutdown().await;
}

#[tokio::test]
async fn web_and_native_share_a_counter() {
    let server = Server::start(config()).await.unwrap();
    let mut native = TcpStream::connect(server.addr.unwrap()).await.unwrap();
    send(&mut native, b"Y 8\nk5-net/1").await;
    for (origin, allowed) in [
        ("https://example.org", false),
        ("https://k5-wiki.pages.dev", true),
    ] {
        let mut ws = TcpStream::connect(server.dashboard_addr.unwrap())
            .await
            .unwrap();
        ws.write_all(format!("GET /presence HTTP/1.1\r\nHost: localhost\r\nOrigin: {origin}\r\nConnection: Upgrade\r\nUpgrade: websocket\r\nSec-WebSocket-Version: 13\r\nSec-WebSocket-Key: dGhlIHNhbXBsZSBub25jZQ==\r\n\r\n").as_bytes()).await.unwrap();
        let mut headers = Vec::new();
        timeout(Duration::from_secs(2), async {
            while !headers.ends_with(b"\r\n\r\n") {
                headers.push(ws.read_u8().await.unwrap());
            }
        })
        .await
        .unwrap();
        if !allowed {
            assert!(headers.starts_with(b"HTTP/1.1 403"));
            expect(&server, 1).await;
            continue;
        }
        assert!(headers.starts_with(b"HTTP/1.1 101"));
        assert_eq!(
            timeout(Duration::from_secs(2), ws.read_u16())
                .await
                .unwrap()
                .unwrap(),
            0x8900
        );
        ws.write_all(&[0x8a, 0x80, 1, 2, 3, 4]).await.unwrap();
        expect(&server, 2).await;
        drop(ws);
        expect(&server, 1).await;
    }
    drop(native);
    expect(&server, 0).await;
    server.shutdown().await;
}
