import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { runInNewContext } from 'node:vm';

const player = await readFile(new URL('../../eidos/web/player.js', import.meta.url), 'utf8');

test('only a running web game holds a presence connection', () => {
  const events = {};
  const sockets = [];
  const start = {};
  const worker = { postMessage() {} };
  const canvas = { focus() {}, getContext: () => ({ drawImage() {} }) };
  const origin = 'https://k5-wiki.pages.dev';
  const context = {
    URL, location: { origin }, clearTimeout,
    document: {
      currentScript: { src: origin + '/play/player.js' },
      querySelector: id => ({ '#start': start, canvas })[id] ?? {},
    },
    Worker: function () { return worker; },
    ResizeObserver: class { observe() {} },
    addEventListener(name, fn) { events[name] = fn; },
    WebSocket: class {
      constructor(url) { this.url = url; sockets.push(this); }
      close() { this.closed = true; }
    },
  };
  runInNewContext(player, context);
  start.onclick();
  worker.onmessage({ data: { save: 'Ready' } });
  assert.equal(sockets.length, 0);
  const frame = () => worker.onmessage({ data: { bitmap: { close() {} }, w: 256, h: 192 } });
  frame();
  frame();
  assert.equal(sockets.length, 1);
  assert.equal(sockets[0].url, 'wss://k5-dashboard.nikev.fr/presence');
  events.pagehide();
  assert.ok(sockets[0].closed);
  events.pageshow();
  assert.equal(sockets.length, 2);
  worker.onmessage({ data: 'Engine returned' });
  assert.ok(sockets[1].closed);
  events.pageshow();
  assert.equal(sockets.length, 2);
});

test('web multiplayer preserves byte order across message boundaries', async () => {
  const source = await readFile(new URL('../../eidos/web/worker.js', import.meta.url), 'utf8');
  const mem = new Uint8Array(64);
  let ws;
  const sockets = runInNewContext(source.slice(source.indexOf('function relaySockets()'), source.indexOf('// JSPI preserves')) + '\nrelaySockets()', {
    mem, Uint8Array, ArrayBuffer,
    WebSocket: class {
      static OPEN = 1;
      static CONNECTING = 0;
      readyState = 0;
      bufferedAmount = 0;
      constructor(url) { this.url = url; ws = this; }
      send(data) { this.sent = data.slice(); }
      close() { this.readyState = 3; }
    },
  });
  const s = sockets.sock_open();
  assert.equal(sockets.sock_relay(s), 1);
  assert.equal(ws.url, 'wss://k5-dashboard.nikev.fr/relay');
  assert.equal(sockets.sock_poll(s, 1), 0);
  ws.readyState = 1;
  assert.equal(sockets.sock_poll(s, 1), 1);
  assert.equal(sockets.sock_recv(s, 0, 4), -2);
  for (const data of [[1,2,3], [4,5]]) ws.onmessage({ data: Uint8Array.from(data).buffer });
  assert.equal(sockets.sock_recv(s, 0, 2), 2);
  assert.equal(sockets.sock_recv(s, 2, 4), 1);
  assert.equal(sockets.sock_recv(s, 3, 4), 2);
  assert.equal(sockets.sock_send(s, 0, 5), 5);
  assert.deepEqual([...ws.sent], [1,2,3,4,5]);
  sockets.sock_close(s);
  assert.equal(ws.readyState, 3);
});
