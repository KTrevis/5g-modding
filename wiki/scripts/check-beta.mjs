import { checkDashboard } from './check-dashboard.mjs';
import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { join } from 'node:path';
import { runInNewContext } from 'node:vm';
import { gunzipSync } from 'node:zlib';

const root = join(import.meta.dirname, '../dist-beta');
await checkDashboard(root);
const read = path => readFile(join(root, path));
const json = async path => JSON.parse(await read(path));
assert.deepEqual(await read('_worker.js'), await readFile(join(import.meta.dirname, 'launch.mjs')));
assert.deepEqual(await read("_routes.json"), await readFile(join(import.meta.dirname, "_routes.json")));
for (const entry of await readdir(root, { recursive: true, withFileTypes: true })) {
  assert.ok(!entry.isSymbolicLink() && !/\.(nds|sav|followers|appimage)$/i.test(entry.name), entry.name);
}
assert.match(String(await read('index.html')), /href="\/download\/"/);
const downloads = String(await read('download/index.html'));
assert.ok(downloads.includes('href="/play/"'));
if (!process.env.K5_DOWNLOAD_URL) {
  const base = 'https://github.com/KTrevis/5g-modding/releases/latest/download';
  for (const name of ['windows.zip', 'macos.zip', 'linux.AppImage', 'linux-aarch64.AppImage', 'android.apk', 'ios.ipa']) {
    assert.ok(downloads.includes(`href="${base}/${name}"`), `Missing permanent download link for ${name}`);
  }
}
assert.match(String(await read('play/index.html')), /src="\/play\/player.js"/);
const [index, ids, mods, version, mounts] = await json('play/files.json');
const recipe = await json('play/import/manifest.json');
assert.equal(version, recipe.version);
const archives = recipe.jobs.flatMap(job => job.inputs).filter(path => path.startsWith('rom/'));
assert.deepEqual(Object.keys(recipe.sequelInputs).sort(), [...new Set(archives.map(path => path.slice(4)))].sort());
for (const [name, id] of Object.entries(recipe.sequelInputs)) assert.equal(name, `black2/${id}`);
const pack = recipe.jobs.find(job => job.module === 'followers').output;
assert.equal(mounts[pack], 'mods/followers/' + pack);
assert.ok(!ids.includes(mounts[pack]));
assert.ok(mods.includes('/mods/kanto'));
assert.ok(mods.includes('/mods/navdex'));
for (const member of ['2/4/676', '2/5/1011', '2/5/1012']) {
  assert.ok(index['mods/kanto/a/0/' + member] > 0);
}
assert.ok(ids.every(id => id.startsWith('mods/') && !/\.(sav|nds|followers)$/i.test(id)));
assert.equal(gunzipSync(await read('play/mods.bin')).length, ids.reduce((n, id) => n + index[id], 0));
const game = await WebAssembly.compile(await read('play/game.wasm'));
// Build the actual worker's import table without starting the game. Node
// versions without JSPI only need a placeholder for suspended callbacks.
const sandbox = {
  importScripts() {}, TextEncoder, TextDecoder,
  WebAssembly: { Suspending: WebAssembly.Suspending ?? class {} },
};
runInNewContext(String(await read('play/worker.js')), sandbox);
sandbox.eidosImports(WebAssembly.Module.imports(game));
const exported = new Set(WebAssembly.Module.exports(game).filter(e => e.kind === 'function').map(e => e.name));
// Check the entry points used by the worker shipped in this package.
const worker = String(await read('play/worker.js'));
for (const [, name] of worker.matchAll(/\bgame\.(web_\w+)\(/g)) {
  assert.ok(exported.has(name), `Missing worker entry point: ${name}`);
}
// A weak Lua hook can link as a stub. The affected screen then silently falls back.
const [names] = WebAssembly.Module.customSections(game, 'name');
assert.ok(names, 'Expected function names from the web build');
const symbols = Buffer.from(names);
for (const name of [
  'eidos_ui_field_panel', 'eidos_ui_field_overlay', 'eidos_ui_pixels',
  'eidos_ui_record_board', 'eidos_ui_dex_page', 'bw_lua_radial_light',
  'bw_lookout_view', 'bw_lookout_snapshot',
]) {
  assert.ok(symbols.includes(name) && !symbols.includes('undefined_weak:' + name), `Missing renderer: ${name}`);
}
console.log('Verified launch worker, pages, WebAssembly and %d mod files.', ids.length);
