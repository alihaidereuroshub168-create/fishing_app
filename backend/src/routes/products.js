import { Router } from 'express';

import { pool } from '../db.js';
import { langOf, productOut, t } from '../i18n.js';

export const productsRouter = Router();

// GET /api/products?category=&type=&search=
// Same rules as the Flutter ProductRepository:
// - search: name contains query (all products)
// - no filters: first 5 products (Home list)
// - filters: match category and/or type (all products)
productsRouter.get('/', async (req, res) => {
  const lang = langOf(req);
  const search = String(req.query.search || '').trim().toLowerCase();
  const category = String(req.query.category || '').trim().toLowerCase();
  const type = String(req.query.type || '').trim().toLowerCase();

  if (search) {
    const like = `%${search}%`;
    const result = await pool.query(
      `SELECT * FROM products
       WHERE LOWER(name) LIKE $1
          OR LOWER(COALESCE(name_en, '')) LIKE $1
          OR LOWER(COALESCE(name_fr, '')) LIKE $1
       ORDER BY CAST(id AS INTEGER)`,
      [like],
    );
    return res.json({ products: result.rows.map((r) => productOut(r, lang)) });
  }

  if (!category && !type) {
    const result = await pool.query(
      'SELECT * FROM products ORDER BY CAST(id AS INTEGER) LIMIT 5',
    );
    return res.json({ products: result.rows.map((r) => productOut(r, lang)) });
  }

  const clauses = [];
  const params = [];
  if (category) {
    params.push(category);
    clauses.push(`category = $${params.length}`);
  }
  if (type) {
    params.push(type);
    clauses.push(`type = $${params.length}`);
  }
  const result = await pool.query(
    `SELECT * FROM products
     WHERE ${clauses.join(' AND ')}
     ORDER BY CAST(id AS INTEGER)`,
    params,
  );
  return res.json({ products: result.rows.map((r) => productOut(r, lang)) });
});

// GET /api/products/:id
productsRouter.get('/:id', async (req, res) => {
  const result = await pool.query('SELECT * FROM products WHERE id = $1', [
    String(req.params.id),
  ]);
  const row = result.rows[0];
  if (!row) {
    return res
      .status(404)
      .json({ error: t(req, 'Product not found', 'Produit introuvable') });
  }
  return res.json({ product: productOut(row, langOf(req)) });
});
