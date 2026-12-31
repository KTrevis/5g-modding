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
