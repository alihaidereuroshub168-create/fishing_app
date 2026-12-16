import cors from 'cors';
import express from 'express';

import { initDb, pool } from './db.js';
import { t } from './i18n.js';
import { authRouter } from './routes/auth.js';
import { deliveryRouter } from './routes/delivery.js';
import { favoritesRouter } from './routes/favorites.js';
import { ordersRouter } from './routes/orders.js';
import { productsRouter } from './routes/products.js';
import { profileRouter } from './routes/profile.js';

const app = express();

app.use(cors());
app.use(express.json());

app.use('/api/auth', authRouter);
app.use('/api/products', productsRouter);
app.use('/api', deliveryRouter);
app.use('/api/favorites', favoritesRouter);
app.use('/api/orders', ordersRouter);
app.use('/api/profile', profileRouter);

// Health check: also reports row counts.
app.get('/api/health', async (_req, res) => {
  const count = async (table) => {
    const result = await pool.query(`SELECT COUNT(*)::int AS n FROM ${table}`);
    return result.rows[0].n;
  };
  res.json({
    status: 'ok',
    database: 'postgres',
    products: await count('products'),
    locals: await count('locals'),
    time_slots: await count('time_slots'),
    users: await count('users'),
    orders: await count('orders'),
  });
});

app.use((req, res) => {
  res.status(404).json({ error: t(req, 'Not found', 'Introuvable') });
});

// Error handler.
app.use((err, req, res, _next) => {
  console.error(err);
  res.status(500).json({
    error: t(req, 'Internal server error', 'Erreur interne du serveur'),
  });
});

const PORT = Number(process.env.PORT) || 3000;

await initDb();

app.listen(PORT, '0.0.0.0', () => {
  console.log(`Kasani Fish API running on http://localhost:${PORT} (Postgres)`);
});
