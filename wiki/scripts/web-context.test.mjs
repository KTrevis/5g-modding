import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { runInNewContext } from 'node:vm';

const web = new URL('../../eidos/web/', import.meta.url);
const glSource = await readFile(new URL('gl.js', web), 'utf8');
const worker = await readFile(new URL('worker.js', web), 'utf8');

function renderer(transfer) {
  let lost = false;
  const gl = { getExtension: () => ({}), isContextLost: () => lost };
  const canvas = {
    getContext: () => gl,
    transferToImageBitmap: transfer,
    width: 768, height: 576,
  };
  const webGL = runInNewContext(glSource + '\nwebGL', { WebAssembly: { Module: { imports: () => [] } } });
  return { gpu: webGL(null, canvas, false), lose: () => { lost = true; } };
}

test('a lost WebGL frame hands the same worker to the software presenter', async () => {
  const messages = [];
  const { gpu, lose } = renderer(() => ({ width: 768, height: 576 }));
  const { sdl } = runInNewContext(worker + `
    game = { memory: { buffer: new ArrayBuffer(16) }, dev_walk_position: () => 0n };
    ({ sdl })
  `, {
    WebAssembly: { Suspending: function (fn) { return fn; } },
    TextEncoder, TextDecoder, performance, setTimeout, importScripts() {},
    postMessage: value => messages.push(value),
  });
  const api = sdl(() => {}, async () => {}, gpu);
  await api.SDL_GL_SwapWindow();
  assert.equal(api.webgl_lost(), false);
  assert.equal(messages[0].label, 'WebGL 2');
  lose();
  await api.SDL_GL_SwapWindow();
  assert.equal(api.webgl_lost(), true);
  const texture = api.SDL_CreateTexture(2, 0, 0, 1, 1);
  api.SDL_UpdateTexture(texture, 0, 4, 4);
  api.SDL_RenderClear();
  api.SDL_RenderTexture(2, texture);
  await api.SDL_RenderPresent();
  const next = messages.at(-1);
  assert.equal(next.frame, 2);
  assert.equal(next.label, 'Software');
  assert.equal(next.pixels.length, 512 * 384 * 4);
});

test('loss during bitmap transfer is recoverable, other errors propagate', () => {
  const { gpu, lose } = renderer(() => { lose(); throw Error('lost during transfer'); });
  assert.equal(gpu.frame(), null);
  const other = renderer(() => { throw Error('unrelated'); });
  assert.throws(() => other.gpu.frame(), /unrelated/);
});
