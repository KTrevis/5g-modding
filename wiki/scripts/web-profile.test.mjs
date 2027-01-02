import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { runInNewContext } from 'node:vm';

const worker = await readFile(new URL('../../eidos/web/worker.js', import.meta.url), 'utf8');

// Each tab has its own game and worker. Only the profile store is shared.
function client(db) {
  let latest;
  const game = {
    web_save_state: () => 0,
    web_save_failed() { this.failed = true; },
  };
  const openProfile = runInNewContext(worker + '\ngame = exports; openProfile', {
    TextEncoder, TextDecoder, importScripts() {}, exports: game,
    indexedDB: { open: () => request(db) },
    postMessage(data) { if (data.save) latest = data; },
  });
  return { game, openProfile, status: () => latest };
}

function request(result) {
  const req = { result };
  queueMicrotask(() => req.onsuccess());
  return req;
}

test('an aborted second write warns the page and the game and preserves the first save', async () => {
  let committed, transactions = 0;
  const db = { transaction() {
    transactions++;
    const tx = {
      objectStore: () => ({
        get: () => request(committed),
        put(value) { committed = structuredClone(value); queueMicrotask(() => tx.oncomplete()); },
      }),
      abort() { queueMicrotask(() => tx.onabort()); },
    };
    return tx;
  } };
  const first = client(db), second = client(db);
  const a = await first.openProfile('profile'), b = await second.openProfile('profile');
  const path = 'profile/saves/game.sav';
  async function save(profile, data) {
    profile.change(path);
    await profile.flush(new Map([[path, { size: 1, data }]]), new Map());
  }
  await save(a, 1);
  assert.match(first.status().save, /^Saved in this browser/);
  assert.equal(first.game.failed, undefined);
  await save(b, 2);
  assert.equal(second.status().failed, true);
  assert.match(second.status().save, /^NOT SAVED.*Another tab/);
  assert.equal(second.game.failed, true);
  const count = transactions;
  await save(b, 3);
  assert.equal(transactions, count);
  assert.equal(committed.revision, 1);
  assert.equal(committed.entries[0][1].data, 1);
});
