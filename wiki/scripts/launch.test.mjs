import assert from 'node:assert/strict';
import test from 'node:test';
import worker from './launch.mjs';

for (const delta of [-1, 0, 1]) {
  test('Paris midnight with offset ' + delta + ' ms', async t => {
    const launch = 1798758000000;
    t.mock.method(Date, 'now', () => launch + delta);
    const env = { ASSETS: { fetch: () => new Response('asset') } };
    for (const path of ['/download', '/download/', '/play/', '/play/index.html', '/play/game.wasm', '/play/import/manifest.json', '/play/mods.bin', '/%70lay/', '/play/?test=wiki']) {
      const result = await worker.fetch(new Request('https://wiki.example' + path), env);
      assert.equal(result.status, delta < 0 ? 404 : 200, path);
      if (delta < 0) assert.equal(result.headers.get('Cache-Control'), 'no-store');
    }
    for (const path of ['/', '/modding/', '/pokedex/1/']) {
      const response = await worker.fetch(new Request('https://wiki.example' + path), env);
      assert.equal(response.status, 200);
    }
  });
}

test('show the source link only after launch and anonymous GitHub access', async t => {
  let now = 1798757999999;
  t.mock.method(Date, 'now', () => now);
  const env = { ASSETS: { fetch: () => new Response('guide', { headers: { 'Content-Type': 'text/html' } }) } };
  const request = new Request('https://wiki.example/download/');
  let status = 404;
  const github = t.mock.method(globalThis, 'fetch', async (url, options) => {
    assert.equal(url, 'https://github.com/KTrevis/5g-modding');
    assert.equal(options.method, 'HEAD');
    return new Response(null, { status });
  });
  assert.equal((await worker.fetch(request, env)).status, 404);
  assert.equal(github.mock.callCount(), 0);
  now++;
  for (status of [404, 503]) assert.equal(await (await worker.fetch(request, env)).text(), 'guide');
  status = 200;
  globalThis.HTMLRewriter = class {
    on(selector, handler) {
      assert.equal(selector, 'header a.github');
      const attributes = new Map([['hidden', '']]);
      handler.element({
        setAttribute: (name, value) => attributes.set(name, value),
        removeAttribute: name => attributes.delete(name),
      });
      assert.equal(attributes.has('hidden'), false);
      this.url = attributes.get('href');
      return this;
    }
    transform() { return new Response(this.url); }
  };
  t.after(() => { delete globalThis.HTMLRewriter; });
  for (const path of ['/', '/download/', '/modding/', '/play/', '/pokedex/1/']) {
    const result = await worker.fetch(new Request('https://wiki.example' + path), env);
    assert.equal(await result.text(), 'https://github.com/KTrevis/5g-modding');
  }
  assert.equal(github.mock.callCount(), 3);
});
