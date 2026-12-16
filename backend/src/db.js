import { existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import bcrypt from 'bcryptjs';
import pg from 'pg';

import { DB_PATH } from './auth-config.js';
import { defaultFavorites, locals, products, timeSlots } from './seed.js';

const { Pool } = pg;

const __dirname = dirname(fileURLToPath(import.meta.url));
const backendDir = join(__dirname, '..');
const rootDir = join(backendDir, '..');

// Load local env files without overwriting variables already in the environment.
for (const file of [
  join(rootDir, '.env.local'),
  join(rootDir, '.env'),
  join(backendDir, '.env.local'),
  join(backendDir, '.env'),
]) {
  if (existsSync(file)) {
    try {
      process.loadEnvFile(file);
    } catch {
      // Ignore unreadable env files.
    }
  }
}

if (!process.env.DATABASE_URL) {
  console.error(
    'DATABASE_URL is not set. Add it to kasani_fish/.env.local or the environment.',
  );
  process.exit(1);
}

const rawUrl = String(process.env.DATABASE_URL);
const useSsl = !rawUrl.includes('sslmode=disable');

// Drop sslmode from the URL: the ssl option below sets TLS explicitly.
let connectionString = rawUrl;
try {
  const url = new URL(rawUrl);
  url.searchParams.delete('sslmode');
  connectionString = url.toString();
} catch {
  // Keep the raw URL if parsing fails.
}

export const pool = new Pool({
  connectionString,
  ssl: useSsl ? { rejectUnauthorized: false } : false,
});

async function createSchema() {
  await pool.query(`
    CREATE TABLE IF NOT EXISTS users (
      id SERIAL PRIMARY KEY,
      name TEXT NOT NULL,
      email TEXT NOT NULL UNIQUE,
      password_hash TEXT NOT NULL,
      restaurant_name TEXT NOT NULL,
      address TEXT NOT NULL,
      role TEXT NOT NULL DEFAULT 'cliente'
    );

    CREATE TABLE IF NOT EXISTS products (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      name_en TEXT,
      name_fr TEXT,
      unit TEXT NOT NULL,
      category TEXT NOT NULL,
      type TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS favorites (
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      product_id TEXT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
      PRIMARY KEY (user_id, product_id)
    );

    CREATE TABLE IF NOT EXISTS locals (
      id INTEGER PRIMARY KEY,
      name TEXT NOT NULL,
      name_en TEXT,
      name_fr TEXT
    );

    CREATE TABLE IF NOT EXISTS time_slots (
      id INTEGER PRIMARY KEY,
      label TEXT NOT NULL
    );

    CREATE TABLE IF NOT EXISTS orders (
      id SERIAL PRIMARY KEY,
      code TEXT NOT NULL UNIQUE,
      user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
      date TEXT NOT NULL,
      delivery_date TEXT NOT NULL,
      time_slot TEXT NOT NULL,
      local TEXT NOT NULL,
      comment TEXT,
      status TEXT NOT NULL DEFAULT 'registrado'
    );

    CREATE TABLE IF NOT EXISTS order_items (
      id SERIAL PRIMARY KEY,
      order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
      product_id TEXT,
      name TEXT NOT NULL,
      quantity INTEGER NOT NULL,
      unit TEXT NOT NULL,
      note TEXT
    );

    CREATE TABLE IF NOT EXISTS password_resets (
      email TEXT PRIMARY KEY,
      code TEXT NOT NULL,
      expires_at TEXT NOT NULL
    );
  `);
}

async function seed() {
  for (const p of products) {
    await pool.query(
      `INSERT INTO products (id, name, name_en, name_fr, unit, category, type)
       VALUES ($1, $2, $3, $4, $5, $6, $7)
       ON CONFLICT (id) DO UPDATE SET
         name = EXCLUDED.name,
         name_en = EXCLUDED.name_en,
         name_fr = EXCLUDED.name_fr`,
      [p.id, p.name, p.nameEn, p.nameFr, p.unit, p.category, p.type],
    );
  }

  for (const l of locals) {
    await pool.query(
      `INSERT INTO locals (id, name, name_en, name_fr)
       VALUES ($1, $2, $3, $4)
       ON CONFLICT (id) DO UPDATE SET
         name = EXCLUDED.name,
         name_en = EXCLUDED.name_en,
         name_fr = EXCLUDED.name_fr`,
      [l.id, l.name, l.nameEn, l.nameFr],
    );
  }

  for (const s of timeSlots) {
    await pool.query(
      `INSERT INTO time_slots (id, label) VALUES ($1, $2)
       ON CONFLICT (id) DO NOTHING`,
      [s.id, s.label],
    );
  }
}

/// One-time copy of data from the old local SQLite file (users, favorites,
/// orders) into an empty Postgres database, so existing accounts keep working.
async function migrateSqliteIfNeeded() {
  if (!existsSync(DB_PATH)) return;

  const { rows } = await pool.query('SELECT COUNT(*)::int AS n FROM users');
  if (rows[0].n > 0) return;

  let sqlite;
  try {
    const { DatabaseSync } = await import('node:sqlite');
    sqlite = new DatabaseSync(DB_PATH, { readOnly: true });
  } catch {
    return;
  }

  try {
    const users = sqlite.prepare('SELECT * FROM users').all();
    for (const u of users) {
      await pool.query(
        `INSERT INTO users (id, name, email, password_hash, restaurant_name, address, role)
         VALUES ($1, $2, $3, $4, $5, $6, $7)
         ON CONFLICT (email) DO NOTHING`,
        [u.id, u.name, u.email, u.password_hash, u.restaurant_name, u.address, u.role],
      );
    }

    const favorites = sqlite.prepare('SELECT * FROM favorites').all();
    for (const f of favorites) {
      await pool.query(
        `INSERT INTO favorites (user_id, product_id) VALUES ($1, $2)
         ON CONFLICT DO NOTHING`,
        [f.user_id, f.product_id],
      );
    }

    const orders = sqlite.prepare('SELECT * FROM orders').all();
    for (const o of orders) {
      await pool.query(
        `INSERT INTO orders (id, code, user_id, date, delivery_date, time_slot, local, comment, status)
         VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9)
         ON CONFLICT (code) DO NOTHING`,
        [o.id, o.code, o.user_id, o.date, o.delivery_date, o.time_slot, o.local, o.comment, o.status],
      );
    }

    const items = sqlite.prepare('SELECT * FROM order_items').all();
    for (const i of items) {
      await pool.query(
        `INSERT INTO order_items (order_id, product_id, name, quantity, unit, note)
         VALUES ($1, $2, $3, $4, $5, $6)`,
        [i.order_id, i.product_id, i.name, i.quantity, i.unit, i.note],
      );
    }

    // Move serial sequences past the migrated ids.
    for (const table of ['users', 'orders', 'order_items']) {
      await pool.query(
        `SELECT setval(
           pg_get_serial_sequence('${table}', 'id'),
           COALESCE((SELECT MAX(id) FROM ${table}), 1),
           (SELECT COUNT(*) > 0 FROM ${table})
         )`,
      );
    }
  } finally {
    sqlite.close();
  }
}

/// Demo account for quick login in development.
async function seedDemoUserIfEmpty() {
  const { rows } = await pool.query('SELECT COUNT(*)::int AS n FROM users');
  if (rows[0].n > 0) return;

  const hash = bcrypt.hashSync('123456', 10);
  const result = await pool.query(
    `INSERT INTO users (name, email, password_hash, restaurant_name, address, role)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING id`,
    [
      'Carlos Ramírez',
      'carlos@elpuerto.pe',
      hash,
      'Cevichería El Puerto',
      'Av. La Marina 1234, Lima',
      'cliente',
    ],
  );
  const userId = result.rows[0].id;
  for (const productId of defaultFavorites) {
    await pool.query(
      `INSERT INTO favorites (user_id, product_id) VALUES ($1, $2)
       ON CONFLICT DO NOTHING`,
      [userId, productId],
    );
  }
}

/// Creates tables, seeds catalog data, migrates legacy data and demo user.
export async function initDb() {
  await createSchema();
  await seed();
  await migrateSqliteIfNeeded();
  await seedDemoUserIfEmpty();
}
