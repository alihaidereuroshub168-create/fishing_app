import { Router } from 'express';

import { pool } from '../db.js';
import { langOf, productOut, t } from '../i18n.js';
import { requireAuth } from '../middleware/auth.js';

export const ordersRouter = Router();

ordersRouter.use(requireAuth);

/// Translates a stored branch name snapshot into the request language.
async function localNameFor(storedName, lang) {
  const result = await pool.query('SELECT * FROM locals');
  for (const row of result.rows) {
    if (
      row.name === storedName ||
      row.name_en === storedName ||
      row.name_fr === storedName
    ) {
      if (lang === 'fr') return row.name_fr || row.name_en || row.name;
      return row.name_en || row.name;
    }
  }
  return storedName;
}

/// Item JSON in the request language. Name comes from the products table
/// when the product still exists, so language switches stay consistent.
async function toOrderItem(row, lang, productsById) {
  if (row.product_id && !productsById.has(row.product_id)) {
    const result = await pool.query('SELECT * FROM products WHERE id = $1', [
      row.product_id,
    ]);
    productsById.set(row.product_id, result.rows[0] ?? null);
  }
  const product = row.product_id ? productsById.get(row.product_id) : null;
  return {
    productId: row.product_id,
    name: product ? productOut(product, lang).name : row.name,
    quantity: row.quantity,
    unit: row.unit,
    note: row.note ?? null,
  };
}

/// Loads an order row and its items as the Flutter Order shape.
async function loadOrder(orderRow, lang, productsById) {
  const itemsResult = await pool.query(
    'SELECT * FROM order_items WHERE order_id = $1 ORDER BY id',
    [orderRow.id],
  );
  const items = [];
  for (const item of itemsResult.rows) {
    items.push(await toOrderItem(item, lang, productsById));
  }
  return {
    id: orderRow.code,
    date: orderRow.date,
    deliveryDate: orderRow.delivery_date,
    timeSlot: orderRow.time_slot,
    local: await localNameFor(orderRow.local, lang),
    comment: orderRow.comment ?? null,
    status: orderRow.status,
    items,
  };
}

// GET /api/orders  (newest first)
ordersRouter.get('/', async (req, res) => {
  const lang = langOf(req);
  const result = await pool.query(
    'SELECT * FROM orders WHERE user_id = $1 ORDER BY id DESC',
    [req.userId],
  );
  const productsById = new Map();
  const orders = [];
  for (const row of result.rows) {
    orders.push(await loadOrder(row, lang, productsById));
  }
  return res.json({ orders });
});

// GET /api/orders/:id  (:id is the order code, e.g. KF-1001)
ordersRouter.get('/:id', async (req, res) => {
  const result = await pool.query(
    'SELECT * FROM orders WHERE code = $1 AND user_id = $2',
    [String(req.params.id), req.userId],
  );
  const row = result.rows[0];
  if (!row) {
    return res
      .status(404)
      .json({ error: t(req, 'Order not found', 'Commande introuvable') });
  }
  return res.json({
    order: await loadOrder(row, langOf(req), new Map()),
  });
});

// POST /api/orders
// Body: { deliveryDate, timeSlot, local, items: [{ productId, quantity, note? }], comment? }
ordersRouter.post('/', async (req, res) => {
  const lang = langOf(req);
  const { deliveryDate, timeSlot, local, items, comment } = req.body || {};

  const cleanDate = String(deliveryDate || '').trim();
  const cleanSlot = String(timeSlot || '').trim();
  const cleanLocal = String(local || '').trim();
  const cleanComment = String(comment || '').trim();

  if (!cleanDate || !cleanSlot || !cleanLocal) {
    return res.status(400).json({
      error: t(
        req,
        'Complete the delivery details',
        'Complète les détails de livraison',
      ),
    });
  }
  if (!Array.isArray(items) || items.length === 0) {
    return res.status(400).json({
      error: t(req, 'Your cart is empty', 'Ton panier est vide'),
    });
  }

  // Validate items against the products table; name and unit come from the DB.
  const resolved = [];
  for (const item of items) {
    const productId = String(item?.productId || '').trim();
    const quantity = Number(item?.quantity);
    if (!productId || !Number.isInteger(quantity) || quantity <= 0) {
      return res.status(400).json({
        error: t(
          req,
          'Invalid item in order',
          'Article invalide dans la commande',
        ),
      });
    }
    const productResult = await pool.query(
      'SELECT * FROM products WHERE id = $1',
      [productId],
    );
    const product = productResult.rows[0];
    if (!product) {
      return res.status(404).json({
        error: t(
          req,
          `Product not found: ${productId}`,
          `Produit introuvable : ${productId}`,
        ),
      });
    }
    const note = String(item?.note || '').trim();
    resolved.push({
      productId: product.id,
      name: productOut(product, lang).name,
      quantity,
      unit: product.unit,
      note: note || null,
    });
  }

  const client = await pool.connect();
  let code;
  try {
    await client.query('BEGIN');
    const nextResult = await client.query(
      'SELECT COALESCE(MAX(id), 0) + 1 AS n FROM orders',
    );
    code = `KF-${1000 + Number(nextResult.rows[0].n)}`;
    const dateIso = new Date().toISOString();

    const orderResult = await client.query(
      `INSERT INTO orders (code, user_id, date, delivery_date, time_slot, local, comment, status)
       VALUES ($1, $2, $3, $4, $5, $6, $7, 'registrado')
       RETURNING id`,
      [
        code,
        req.userId,
        dateIso,
        cleanDate,
        cleanSlot,
        cleanLocal,
        cleanComment || null,
      ],
    );
    const orderDbId = orderResult.rows[0].id;

    for (const item of resolved) {
      await client.query(
        `INSERT INTO order_items (order_id, product_id, name, quantity, unit, note)
         VALUES ($1, $2, $3, $4, $5, $6)`,
        [orderDbId, item.productId, item.name, item.quantity, item.unit, item.note],
      );
    }
    await client.query('COMMIT');

    const rowResult = await pool.query(
      'SELECT * FROM orders WHERE code = $1',
      [code],
    );
    return res.status(201).json({
      order: await loadOrder(rowResult.rows[0], lang, new Map()),
    });
  } catch (err) {
    await client.query('ROLLBACK');
    throw err;
  } finally {
    client.release();
  }
});
