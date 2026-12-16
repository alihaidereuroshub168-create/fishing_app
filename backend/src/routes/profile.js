import { Router } from 'express';

import { pool } from '../db.js';
import { t } from '../i18n.js';
import { requireAuth } from '../middleware/auth.js';

export const profileRouter = Router();

profileRouter.use(requireAuth);

const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

function toUser(row) {
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    restaurantName: row.restaurant_name,
    address: row.address,
    role: row.role,
  };
}

// GET /api/profile
profileRouter.get('/', async (req, res) => {
  const result = await pool.query('SELECT * FROM users WHERE id = $1', [
    req.userId,
  ]);
  const user = result.rows[0];
  if (!user) {
    return res
      .status(404)
      .json({ error: t(req, 'User not found', 'Utilisateur introuvable') });
  }
  return res.json({ user: toUser(user) });
});

// PUT /api/profile  { name, email, restaurantName, address }
profileRouter.put('/', async (req, res) => {
  const { name, email, restaurantName, address } = req.body || {};

  const cleanName = String(name || '').trim();
  const cleanEmail = String(email || '').trim().toLowerCase();
  const cleanRestaurant = String(restaurantName || '').trim();
  const cleanAddress = String(address || '').trim();

  if (!cleanName || !cleanEmail || !cleanRestaurant || !cleanAddress) {
    return res
      .status(400)
      .json({ error: t(req, 'Complete all fields', 'Remplis tous les champs') });
  }
  if (!EMAIL_RE.test(cleanEmail)) {
    return res
      .status(400)
      .json({ error: t(req, 'Enter a valid email', 'Entre un e-mail valide') });
  }

  const takenResult = await pool.query(
    'SELECT id FROM users WHERE email = $1 AND id != $2',
    [cleanEmail, req.userId],
  );
  if (takenResult.rows.length > 0) {
    return res.status(409).json({
      error: t(
        req,
        'This email is already registered',
        'Cet e-mail est déjà enregistré',
      ),
    });
  }

  const result = await pool.query(
    `UPDATE users
     SET name = $1, email = $2, restaurant_name = $3, address = $4
     WHERE id = $5
     RETURNING *`,
    [cleanName, cleanEmail, cleanRestaurant, cleanAddress, req.userId],
  );
  return res.json({ user: toUser(result.rows[0]) });
});
