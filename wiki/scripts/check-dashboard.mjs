import assert from 'node:assert/strict';
import { readFile, readdir } from 'node:fs/promises';
import { join } from 'node:path';

export async function checkDashboard(root) {
  const page = await readFile(join(root, 'dashboard/index.html'), 'utf8');
  assert.match(page, /name="robots" content="noindex, nofollow"/);
  assert.match(page, /data-pagefind-ignore="all"/);
  assert.doesNotMatch(page, /href="\/(download|play)\//);
  for (const path of await readdir(root, { recursive: true })) {
    if (!/\.(html|xml)$/.test(path)) continue;
    const source = await readFile(join(root, path), 'utf8');
    assert.doesNotMatch(source, /(?:href=["']|<loc>)(?:https?:\/\/[^/]+)?\/dashboard(?:[/?#"'<>]|$)/i, path);
  }
}
