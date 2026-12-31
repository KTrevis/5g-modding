import { checkDashboard } from './check-dashboard.mjs';
import { join } from 'node:path';
import { checkPublic } from './public-output.mjs';

const root = join(import.meta.dirname, '../dist');
await checkPublic(root);
await checkDashboard(root);
