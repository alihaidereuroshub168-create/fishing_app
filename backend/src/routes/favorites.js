import { Router } from 'express';

import { pool } from '../db.js';
import { langOf, productOut, t } from '../i18n.js';
import { requireAuth } from '../middleware/auth.js';

export const favoritesRouter = Router();

favoritesRouter.use(requireAuth);

// GET /api/favorites
favoritesRouter.get('/', async (req, res) => {
  const lang = langOf(req);
  const result = await pool.query(
    `SELECT p.* FROM favorites f
     JOIN products p ON p.id = f.product_id
     WHERE f.user_id = $1
     ORDER BY CAST(p.id AS INTEGER)`,
    [req.userId],
  );
  return res.json({ favorites: result.rows.map((r) => productOut(r, lang)) });
});

// POST /api/favorites  { productId }
favoritesRouter.post('/', async (req, res) => {
  const productId = String(req.body?.productId || '').trim();
  if (!productId) {
    return res.status(400).json({
      error: t(req, 'productId is required', 'productId est requis'),
    });
  }

  const productResult = await pool.query(
    'SELECT * FROM products WHERE id = $1',
    [productId],
  );
  const product = productResult.rows[0];
  if (!product) {
    return res
      .status(404)
      .json({ error: t(req, 'Product not found', 'Produit introuvable') });
  }

  await pool.query(
    `INSERT INTO favorites (user_id, product_id) VALUES ($1, $2)
     ON CONFLICT DO NOTHING`,
    [req.userId, productId],
  );

  return res
    .status(201)
    .json({ favorite: productOut(product, langOf(req)) });
});

// DELETE /api/favorites/:productId
favoritesRouter.delete('/:productId', async (req, res) => {
  await pool.query(
    'DELETE FROM favorites WHERE user_id = $1 AND product_id = $2',
    [req.userId, String(req.params.productId)],
  );
  return res.status(204).end();
});
