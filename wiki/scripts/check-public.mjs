import { join } from 'node:path';
import { checkPublic } from './public-output.mjs';

await checkPublic(join(import.meta.dirname, '../dist'));
