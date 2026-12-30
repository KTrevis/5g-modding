// Backwards-compatible entry point. The editor, live sync and CLI share Kenon's compiler.
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const path = relative => fileURLToPath(new URL(relative, import.meta.url));
const result = spawnSync(path('../scripts/maps/kenon-map'), ['geography', path('.'), ...process.argv.slice(2)], {stdio: 'inherit'});
if (result.error) throw result.error;
process.exitCode = result.status ?? 1;
