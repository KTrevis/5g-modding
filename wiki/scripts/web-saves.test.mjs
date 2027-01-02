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
    'install/profiles.c', 'install/fsutil.c', 'install/family.c', 'web/save.c',
    'sdk/plat_save.c', 'sdk/plat_dir.c', 'sdk/save.c', 'sdk/save_tidy.c', '-o', file], { cwd });
  const wasm = await readFile(file);
  const source = await readFile(new URL('web/worker.js', cwd), 'utf8');
  const messages = [];
  // Model IndexedDB's copy on read and write across two worker boots.
  function request(result) {
    const req = { result };
    queueMicrotask(() => req.onsuccess());
    return req;
  }
  const profiles = new Map();
  const db = {
    transaction() {
      const tx = {
        abort: () => tx.onabort(),
        objectStore: () => ({
          get: key => request(structuredClone(profiles.get(key))),
          put(value, key) {
            profiles.set(key, structuredClone(value));
            queueMicrotask(() => tx.oncomplete());
          },
        }),
      };
      return tx;
    },
  };
  const context = {
    WebAssembly, URLSearchParams, TextEncoder, TextDecoder, performance, crypto, setTimeout,
    location: { pathname: '/worker.js' }, indexedDB: { open: () => request(db) },
    importScripts() {}, postMessage: value => messages.push(value),
    fetch: async path => path === 'game.wasm'
      ? new Response(wasm, { headers: { 'Content-Type': 'application/wasm' } })
      : Response.json([{}, [], []]),
  };
  const { boot, eidosImports, exports } = runInNewContext(source + '\n;({ boot, eidosImports, exports: () => game })', context);
  // Capture the same flush callback normally invoked by the frame presenter.
  let system;
  const wasi = context.wasi;
  context.wasi = (...args) => (system = wasi(...args));
  await t.test('rejects unknown Eidos imports before the first call', () => {
    for (const name of ['unknown', 'toString']) {
      assert.throws(() => eidosImports([{ module: 'eidos', name, kind: 'function' }]),
        { message: 'Unhandled import: eidos.' + name });
    }
  });
  try {
    await boot('?software&test=save');
  } catch (error) {
    t.diagnostic(messages.join(' '));
    throw error;
  }
  assert.ok(messages.includes('web save checks passed'), JSON.stringify(messages));
  await t.test('reloads a migrated campaign with its save, slots and mod state', async () => {
    await system.flush();
    const snapshot = profiles.get('test-save-kanto');
    assert.equal(snapshot?.revision, 1);
    assert.ok(!snapshot.entries.some(([key]) => key.startsWith('profile/saves/campaign-kanto.tmp/')));
    await boot('?software&test=save');
    assert.ok(messages.includes('web campaign reloaded'), JSON.stringify(messages));
  });
  await t.test('recovers only a complete orphaned Kanto copy without an active save', async () => {
    const root = 'profile/saves/';
    const dest = root + 'campaign-kanto';
    const stage = dest + '.tmp';
    const original = new Map(profiles.get('test-save-kanto').entries);
    const legacy = new Map([[dest, { dir: true }]]);
    const names = ['pokeblack.sav', 'slot.txt', 'slots', 'slots/save2.sav', 'mods',
      'mods/kanto-lab', 'mods/kanto-lab/slots-save2.bin'];
    for (const name of names) {
      const file = original.get(root + name);
      assert.ok(file, name);
      legacy.set(root + name, file);
      legacy.set(stage + '/' + name, structuredClone(file));
    }
    async function reload(entries, key = 'test-recovery-kanto') {
      profiles.set(key, { entries: [...entries], revision: 3 });
      const profile = await context.openProfile(key);
      await wasi({}, [], [], false, profile, null, []).flush();
      return profiles.get(key);
    }
    const fixed = await reload(legacy);
    assert.equal(fixed.revision, 4);
    const files = new Map((await context.openProfile('test-recovery-kanto')).entries);
    for (const name of names) {
      assert.deepEqual(files.get(root + name), original.get(root + name));
      assert.deepEqual(files.get(dest + '/' + name), original.get(root + name));
      assert.ok(!files.has(stage + '/' + name));
    }

    // Removing the first slot does not remove other games from the profile.
    const secondary = new Map(legacy);
    for (const base of [root, stage + '/']) secondary.delete(base + 'pokeblack.sav');
    const resumed = await reload(secondary);
    assert.equal(resumed.revision, 4);
    assert.deepEqual(new Map(resumed.entries).get(dest + '/slots/save2.sav'),
      original.get(root + 'slots/save2.sav'));
    const noSave = new Map(secondary);
    for (const base of [root, stage + '/']) noSave.delete(base + 'slots/save2.sav');
    assert.deepEqual(await reload(noSave), { entries: [...noSave], revision: 3 });
    for (const name of ['slots/save12.sav', 'games/game1.sav', 'multiplayer/session.sav',
      'multiplayer/games/Game A/host.sav']) {
      const entries = new Map(noSave);
      const save = original.get(root + 'slots/save2.sav');
      for (const base of [root, stage + '/']) {
        let parent = base;
        for (const dir of name.split('/').slice(0, -1)) {
          entries.set(parent + dir, { dir: true });
          parent += dir + '/';
        }
        entries.set(base + name, structuredClone(save));
      }
      const result = await reload(entries);
      assert.equal(result.revision, 4, name);
      assert.deepEqual(new Map(result.entries).get(dest + '/' + name), save);
    }

    // An old worker may have booted a new game after losing the copied files.
    // Even before a manual save, the game writes firmware and mod state.
    const booted = structuredClone(legacy);
    const firmware = { data: new Uint8Array(0x40000), size: 0x40000 };
    const fresh = { data: new Uint8Array([9, 8, 7]), size: 3 };
    const sidecar = '/kanto-lab/pokeblack.bin';
    const backup = dest + '.previous-mods';
    booted.set(dest + '/firmware.bin', firmware);
    booted.set(dest + '/mods', { dir: true });
    booted.set(dest + '/mods/kanto-lab', { dir: true });
    booted.set(dest + '/mods' + sidecar, fresh);
    const recovered = await reload(booted);
    const restored = new Map(recovered.entries);
    assert.equal(recovered.revision, 4);
    assert.deepEqual(restored.get(dest + '/firmware.bin'), firmware);
    assert.deepEqual(restored.get(backup + sidecar), fresh);
    assert.ok(!restored.has(dest + '/mods' + sidecar));
    for (const name of names) assert.deepEqual(restored.get(dest + '/' + name), original.get(root + name));
    assert.deepEqual(await reload(restored), { entries: [...restored], revision: 3 });
    for (const conflict of ['/slots/save2.sav', '/mods' + sidecar + '.pending', '/tidy.txt', '.previous-mods']) {
      const entries = new Map(booted).set(dest + conflict, fresh);
      assert.deepEqual(await reload(entries), { entries: [...entries], revision: 3 });
    }

    // Refuse to mix a player's newer campaign or an ambiguous copy with the original.
    for (const change of [
      entries => entries.set(dest + '/pokeblack.sav', original.get(dest + '/pokeblack.sav')),
      entries => entries.set(dest + '/mods', { dir: true }),
      entries => entries.set(stage, { dir: true }),
      entries => entries.delete(stage + '/slot.txt'),
      entries => entries.get(stage + '/mods/kanto-lab/slots-save2.bin').data.fill(0),
      entries => entries.delete(root + 'pokeblack.sav'),
    ]) {
      const entries = structuredClone(legacy);
      change(entries);
      assert.deepEqual(await reload(entries), { entries: [...entries], revision: 3 });
    }
    assert.deepEqual(await reload(legacy, 'test-recovery-black'), { entries: [...legacy], revision: 3 });
  });
  const checks = Object.entries(exports()).filter(([name]) => name.startsWith('check_'));
  assert.equal(checks.length, 29);
  for (const [name, check] of checks) {
    await t.test(name.slice(6), async () => {
      assert.equal(await WebAssembly.promising(check)(), 1);
    });
  }
});
