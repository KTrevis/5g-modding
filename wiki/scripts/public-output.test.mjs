import assert from 'node:assert/strict';
import { mkdir, mkdtemp, rm, symlink, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { checkPublic } from './public-output.mjs';

async function fixture(t) {
  const root = await mkdtemp(join(tmpdir(), 'wiki-public-'));
  t.after(() => rm(root, { recursive: true, force: true }));
  return root;
}

test('ordinary guide links remain public', async t => {
  const root = await fixture(t);
  await writeFile(join(root, 'index.html'), '<a href="/modding/">Modding</a>');
  await checkPublic(root);
});

for (const [path, content] of [
  ['play/index.html', ''],
  ['fr/PLAY.html', ''],
  ['assets/game.wasm', ''],
  ['assets/worker.js', ''],
  ['archive/game.nds', ''],
  ['linux.AppImage', ''],
  ['download/index.html', ''],
  ['fr/DOWNLOAD.html', ''],
  ['index.html', '<a href="/download/">Play</a>'],
  ['links.json', '["/download"]'],
  ['guide/index.html', '<a href="../play/">Web</a>'],
  ['index.html', '<body data-k5-local>'],
  ['sitemap.xml', '<loc>https://example.org/play</loc>'],
  ['links.js', 'location.href = "/play?start"'],
  ['_redirects', '/demo /play/ 302'],
]) {
  test('rejects ' + path, async t => {
    const root = await fixture(t);
    const file = join(root, path);
    await mkdir(dirname(file), { recursive: true });
    await writeFile(file, content);
    await assert.rejects(checkPublic(root), /public build/);
  });
}

test('rejects symlinks', async t => {
  const root = await fixture(t);
  await symlink(root, join(root, 'linked'), 'dir');
  await assert.rejects(checkPublic(root), /Unsafe public build path/);
});
