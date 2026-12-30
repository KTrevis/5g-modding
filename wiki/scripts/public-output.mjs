// Validate the exact output tree used by the Pages command.
import { lstat, readdir, readFile } from 'node:fs/promises';
import { join, relative } from 'node:path';

const blocked = /(?:^|\/)(?:(?:play|download)(?:\/|\.|$)|(?:player|worker|gl|import|library)\.js$|import\/)|\.(?:nds|sav|wasm|followers|appimage)$/i;
const localGame = /Play in browser|data-k5-local|(?:^|[\s"'=\x60>(/])(?:(?:play|download)(?:\/|[?#]|\.html)|(?:player\.js|game\.wasm)\b)|\/(?:play|download)(?=["'\s<]|$)/i;

export async function checkPublic(root) {
  if (!(await lstat(root)).isDirectory()) throw Error('Expected a public build directory');
  for (const entry of await readdir(root, { recursive: true, withFileTypes: true })) {
    const file = join(entry.parentPath, entry.name);
    const path = relative(root, file).replaceAll('\\', '/');
    if (entry.isSymbolicLink() || blocked.test(path)) throw Error('Unsafe public build path: ' + path);
    if (!entry.isFile() || !/\.(?:html|xml|js|json|css|webmanifest)$|(?:^|\/)_redirects$/i.test(path)) continue;
    if (localGame.test(await readFile(file, 'utf8'))) throw Error('Local game reference in public build: ' + path);
  }
}
