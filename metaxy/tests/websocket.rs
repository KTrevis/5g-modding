use futures_util::{SinkExt, StreamExt};
use metaxy::{codec, Config, Server};
use tokio::{
    net::TcpStream,
    time::{timeout, Duration},
};
use tokio_tungstenite::{
    connect_async,
    tungstenite::{client::IntoClientRequest, Message},
    MaybeTlsStream, WebSocketStream,
};

struct Client(WebSocketStream<MaybeTlsStream<TcpStream>>, Vec<u8>);

impl Client {
    async fn open(url: &str, web: bool) -> Self {
        let mut req = url.into_client_request().unwrap();
        if web {
            req.headers_mut()
                .insert("Origin", "https://k5-wiki.pages.dev".parse().unwrap());
        }
        Self(connect_async(req).await.unwrap().0, vec![])
    }
    async fn send(&mut self, kind: u8, payload: &str) {
        let bytes = codec::encode(kind, payload.as_bytes());
        for part in bytes.chunks(7) {
            self.0.send(Message::binary(part.to_vec())).await.unwrap();
        }
    }
    async fn read(&mut self, kind: u8) -> String {
        loop {
            if let Some(i) = self.1.iter().position(|b| *b == b'\n') {
                let n: usize = std::str::from_utf8(&self.1[2..i]).unwrap().parse().unwrap();
                if self.1.len() > i + n {
                    assert_eq!(self.1[0], kind, "{:?}", String::from_utf8_lossy(&self.1));
                    let bytes = self.1.drain(..i + 1 + n).skip(i + 1).collect();
                    return String::from_utf8(bytes).unwrap();
                }
            }
            let msg = timeout(Duration::from_secs(3), self.0.next())
                .await
                .unwrap()
                .unwrap()
                .unwrap();
            assert!(msg.is_binary());
            self.1.extend(msg.into_data());
        }
    }
}

#[tokio::test]
async fn web_and_native_share_a_room_without_tcp_listener() {
    let server = Server::start(Config {
        plain: false,
        dashboard: "127.0.0.1:0".into(),
        ..Config::default()
    })
    .await
    .unwrap();
    assert!(server.addr.is_none() && server.tls_addr.is_none());
    let url = format!("ws://{}/relay", server.dashboard_addr.unwrap());
    let mut host = Client::open(&url, false).await;
    host.send(b'H', "k5-net/1 11111111111111111111111111111111 Native")
        .await;
    let code = host.read(b'C').await;
    assert_eq!(host.read(b'W').await, "1 Native");
    let mut web = Client::open(&url, true).await;
    web.send(
        b'J',
        &format!("k5-net/1 22222222222222222222222222222222 {code} Web"),
    )
    .await;
    assert_eq!(web.read(b'W').await, "2 Web");
    assert_eq!(web.read(b'P').await, "1 Native");
    assert_eq!(host.read(b'P').await, "2 Web");
    web.send(b'D', "1\ntest\nhello").await;
    assert_eq!(host.read(b'D').await, "2\ntest\nhello");
    host.send(b'D', "2\ntest\nworld").await;
    assert_eq!(web.read(b'D').await, "1\ntest\nworld");
    drop(web);
    assert!(host.read(b'X').await.starts_with('2'));
    drop(host);
    server.shutdown().await;
}
