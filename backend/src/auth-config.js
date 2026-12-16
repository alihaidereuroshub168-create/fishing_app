import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const __dirname = dirname(fileURLToPath(import.meta.url));

// Dev fallback secret. Set JWT_SECRET in production.
export const JWT_SECRET =
  process.env.JWT_SECRET || 'kasani-fish-dev-secret-change-me';

export const JWT_EXPIRES_IN = '7d';

export const DB_PATH = join(__dirname, '..', 'data', 'kasani.db');
