// Run with node --test scripts/web-saves.test.mjs after fetching the Eidos WASI SDK.
import assert from 'node:assert/strict';
import { execFileSync, spawnSync } from 'node:child_process';
import { mkdtemp, readFile, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { runInNewContext } from 'node:vm';

test('web worker saves and host imports', async t => {
  const cwd = new URL('../../eidos/', import.meta.url);
  if (!WebAssembly.Suspending || !WebAssembly.promising)
    return t.skip('Requires Node.js with WebAssembly JSPI');
  const dir = await mkdtemp(join(tmpdir(), 'eidos-web-saves-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  let sdk = process.env.WASI_SDK_PREFIX;
  if (!sdk) {
    const tools = spawnSync('python3', ['tools/fetch_wasm.py', '--locate'], { cwd, encoding: 'utf8' });
    sdk = tools.stdout?.match(/^WASI_SDK_PREFIX=(.+)$/m)?.[1];
    if (!sdk) return t.skip('Requires the Eidos WASI SDK');
  }
  const file = join(dir, 'saves.wasm');
  execFileSync(join(sdk, 'bin/clang'), ['-O2', '-Isdk', '-Iinstall', 'tests/test_web_saves.c',
    'tests/test_web_imports.c', 'install/picker.c', 'engine/g2d/par.c',
    'sdk/plat_save.c', 'sdk/plat_dir.c', 'sdk/save.c', 'sdk/save_tidy.c', '-o', file], { cwd });
  const wasm = await readFile(file);
  const source = await readFile(new URL('web/worker.js', cwd), 'utf8');
  const messages = [];
  // Provide an empty browser profile. Use the real loader, filesystem and Wasm runtime.
  function request(result) {
    const req = { result };
    queueMicrotask(() => req.onsuccess());
    return req;
  }
  const db = { transaction: () => ({ objectStore: () => ({ get: () => request(undefined) }) }) };
  const { boot, exports } = runInNewContext(source + '\n;({ boot, exports: () => game })', {
    WebAssembly, URLSearchParams, TextEncoder, TextDecoder, performance, crypto, setTimeout,
    location: { pathname: '/worker.js' }, indexedDB: { open: () => request(db) },
    importScripts() {}, postMessage: value => messages.push(value),
    fetch: async path => path === 'game.wasm'
      ? new Response(wasm, { headers: { 'Content-Type': 'application/wasm' } })
      : Response.json([{}, [], []]),
  });
  try {
    await boot('?software&test=save');
  } catch (error) {
    t.diagnostic(messages.join(' '));
    throw error;
  }
  assert.ok(messages.includes('web save checks passed'), JSON.stringify(messages));
  const checks = Object.entries(exports()).filter(([name]) => name.startsWith('check_'));
  assert.equal(checks.length, 23);
  for (const [name, check] of checks) {
    await t.test(name.slice(6), async () => {
      assert.equal(await WebAssembly.promising(check)(), 1);
    });
  }
});
