import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { runInNewContext } from 'node:vm';

const source = name => readFile(new URL('../../eidos/web/' + name, import.meta.url), 'utf8');
const player = await source('player.js');
const worker = await source('worker.js');

// Connect the page and the worker without starting a game or touching the
// machine's clipboard. Exercise the same SDL imports as the game.
function client({ clipboard } = {}) {
  const events = {}, keys = [];
  const start = {};
  const canvas = { style: {}, focus() {}, getContext: () => ({ drawImage() {} }) };
  let next = 512;
  const game = {
    memory: { buffer: new ArrayBuffer(4096) },
    __wrap_malloc(size) { const p = next; next += size; return p; },
    web_key: (ptr, code, down) => keys.push([code, down]),
  };
  const port = { postMessage(data) {
    if (typeof data !== 'string') host.onmessage({ data });
  } };
  const host = {
    WebAssembly: { Suspending: function (fn) { return fn; } },
    TextEncoder, TextDecoder, importScripts() {}, exports: game,
    postMessage(data) { port.onmessage({ data }); },
  };
  const api = runInNewContext(worker + `
    game = exports;
    refresh();
    ({ sdl: sdl(), native: fibers(), str, copy });
  `, host);
  const page = {
    URL, location: { origin: 'http://localhost', search: '' },
    document: {
      currentScript: { src: 'http://localhost/play/player.js' },
      querySelector: id => ({ '#start': start, canvas })[id] ?? {},
      hasFocus: () => true,
    },
    navigator: { clipboard, userActivation: { isActive: true } },
    Worker: function () { return port; },
    ResizeObserver: class { observe() {} },
    addEventListener(name, fn) { events[name] = fn; },
  };
  runInNewContext(player, page);
  start.onclick();
  function key(type, code, options) {
    let prevented = false;
    events[type]({ target: canvas, code, key: code, preventDefault() { prevented = true; }, ...options });
    return prevented;
  }
  return { ...api, game, page, port, key, keys };
}

test('releasing a key with a modifier or after focus loss cannot leave it down', () => {
  const { key, keys, sdl, page } = client();
  for (const modifier of ['altKey', 'ctrlKey', 'metaKey']) {
    assert.equal(key('keydown', 'ArrowUp', { [modifier]: true }), false);
    assert.equal(key('keydown', 'ArrowUp'), true);
    key('keydown', 'ArrowUp', { repeat: true });
    key('keyup', 'ArrowUp', { [modifier]: true });
    assert.equal(sdl.SDL_PollEvent(32), 1);
    assert.equal(sdl.SDL_PollEvent(32), 1);
    assert.equal(sdl.SDL_PollEvent(32), 0);
    assert.deepEqual(keys.splice(0), [[82, true], [82, false]]);
  }
  key('keydown', 'KeyK');
  page.onblur();
  assert.equal(sdl.SDL_PollEvent(32), 0);
  assert.equal(key('keydown', 'Tab'), false);
  assert.equal(key('keydown', 'Enter', { key: 'Enter', target: { closest: () => true } }), false);
});

test('the options menu receives key events and bindings round-trip by SDL name', () => {
  const { key, keys, sdl, str } = client();
  for (const [code, sc, name] of [
    ['KeyK', 14, 'K'], ['KeyZ', 29, 'Z'], ['Escape', 41, 'Escape'],
    ['Digit0', 39, '0'], ['ShiftRight', 229, 'Right Shift'], ['Backspace', 42, 'Backspace'],
    ['ArrowLeft', 80, 'Left'], ['Space', 44, 'Space'], ['Minus', 45, '-'],
  ]) {
    key('keydown', code);
    key('keyup', code);
    assert.equal(sdl.SDL_PollEvent(32), 1);
    assert.equal(sdl.SDL_PollEvent(32), 1);
    assert.deepEqual(keys.splice(0), [[sc, true], [sc, false]]);
    const ptr = sdl.SDL_GetScancodeName(sc);
    assert.equal(str(ptr), name);
    assert.equal(sdl.SDL_GetScancodeFromName(ptr), sc);
  }
});

test('a quick tap survives one keyboard poll and typing does not press game buttons', () => {
  const { key, keys, sdl, str, game, port, page } = client();
  const down = sc => new Uint8Array(game.memory.buffer)[sdl.SDL_GetKeyboardState(0) + sc];
  key('keydown', 'KeyX');
  key('keyup', 'KeyX');
  assert.equal(down(27), 1);
  page.onblur();
  assert.equal(down(27), 0);

  sdl.SDL_StartTextInput();
  port.onmessage({ data: { w: 1, h: 1, textMode: true, bitmap: { close() {} } } });
  key('keydown', 'KeyX', { key: 'x' });
  key('keyup', 'KeyX', { key: 'x' });
  key('keydown', 'Enter');
  assert.equal(down(27), 0);
  assert.equal(sdl.SDL_PollEvent(32), 1);
  assert.equal(str(32 + 64), 'x');
  assert.equal(sdl.SDL_PollEvent(32), 1);
  assert.deepEqual(keys, [[40, true]]);
  assert.equal(sdl.SDL_PollEvent(32), 0);
});

test('copy and paste await the page and reject denied, oversized or inactive requests', async () => {
  let text = '', reads = 0;
  const clipboard = {
    async writeText(value) { text = value; },
    async readText() { reads++; return text; },
  };
  const { sdl, native, str, copy, page } = client({ clipboard });
  copy(32, 'ABC234');
  assert.equal(await sdl.SDL_SetClipboardText(32), 1);
  assert.equal(text, 'ABC234');
  assert.equal(reads, 0);
  assert.equal(await native.clipboard_get(64, 7), 0);
  assert.equal(str(64), text);
  text = 'éééé';
  assert.equal(await native.clipboard_get(64, 7), -1);
  text = 'ABC2345';
  assert.equal(await native.clipboard_get(64, 7), -1);
  text = 'ABC\0';
  assert.equal(await native.clipboard_get(64, 7), -1);
  assert.equal(str(64), 'ABC234');
  assert.equal(await native.clipboard_get(64, 0), -1);
  page.navigator.userActivation.isActive = false;
  assert.equal(await native.clipboard_get(64, 7), -1);
  page.navigator.userActivation.isActive = true;
  page.document.hasFocus = () => false;
  assert.equal(await native.clipboard_get(64, 7), -1);
  assert.equal(reads, 4);
  page.document.hasFocus = () => true;
  clipboard.readText = clipboard.writeText = async () => { throw Error('Permission denied'); };
  assert.equal(await sdl.SDL_SetClipboardText(32), 0);
  assert.equal(await native.clipboard_get(64, 7), -1);
});
