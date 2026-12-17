import { randomInt } from 'node:crypto';

import bcrypt from 'bcryptjs';
import { Router } from 'express';
import jwt from 'jsonwebtoken';

import { JWT_EXPIRES_IN, JWT_SECRET } from '../auth-config.js';
import { pool } from '../db.js';
import { t } from '../i18n.js';
import { requireAuth } from '../middleware/auth.js';
import { defaultFavorites } from '../seed.js';
import { transporter } from '../email.js';

export const authRouter = Router();

const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/;

/// Maps a DB row to the JSON shape the Flutter User model expects.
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

function signToken(userId) {
  return jwt.sign({ sub: String(userId) }, JWT_SECRET, {
    expiresIn: JWT_EXPIRES_IN,
  });
}

// POST /api/auth/register
authRouter.post('/register', async (req, res) => {
  const { name, email, password, restaurantName, address, role } =
    req.body || {};

  const cleanName = String(name || '').trim();
  const cleanEmail = String(email || '').trim().toLowerCase();
  const cleanRestaurant = String(restaurantName || '').trim();
  const cleanAddress = String(address || '').trim();
  const cleanRole = String(role || 'cliente').trim() || 'cliente';

  if (!cleanName || !cleanEmail || !password || !cleanRestaurant || !cleanAddress) {
    return res
      .status(400)
      .json({ error: t(req, 'Complete all fields', 'Remplis tous les champs') });
  }
  if (!EMAIL_RE.test(cleanEmail)) {
    return res
      .status(400)
      .json({ error: t(req, 'Enter a valid email', 'Entre un e-mail valide') });
  }
  if (String(password).length < 6) {
    return res.status(400).json({
      error: t(
        req,
        'Password must be at least 6 characters',
        'Le mot de passe doit contenir au moins 6 caractères',
      ),
    });
  }

  const existing = await pool.query(
    'SELECT id FROM users WHERE email = $1',
    [cleanEmail],
  );
  if (existing.rows.length > 0) {
    return res.status(409).json({
      error: t(
        req,
        'This email is already registered',
        'Cet e-mail est déjà enregistré',
      ),
    });
  }

  const passwordHash = bcrypt.hashSync(String(password), 10);
  const result = await pool.query(
    `INSERT INTO users (name, email, password_hash, restaurant_name, address, role)
     VALUES ($1, $2, $3, $4, $5, $6)
     RETURNING *`,
    [cleanName, cleanEmail, passwordHash, cleanRestaurant, cleanAddress, cleanRole],
  );
  const user = result.rows[0];

  // New users start with the default favorite products.
  for (const productId of defaultFavorites) {
    await pool.query(
      `INSERT INTO favorites (user_id, product_id) VALUES ($1, $2)
       ON CONFLICT DO NOTHING`,
      [user.id, productId],
    );
  }

  return res.status(201).json({
    token: signToken(user.id),
    user: toUser(user),
  });
});

// POST /api/auth/login
authRouter.post('/login', async (req, res) => {
  const { email, password } = req.body || {};
  const cleanEmail = String(email || '').trim().toLowerCase();

  if (!cleanEmail || !password) {
    return res.status(400).json({
      error: t(
        req,
        'Enter your email and password',
        'Entre ton e-mail et ton mot de passe',
      ),
    });
  }

  const result = await pool.query('SELECT * FROM users WHERE email = $1', [
    cleanEmail,
  ]);
  const user = result.rows[0];
  if (!user || !bcrypt.compareSync(String(password), user.password_hash)) {
    return res.status(401).json({
      error: t(
        req,
        'Wrong email or password',
        'E-mail ou mot de passe incorrect',
      ),
    });
  }

  return res.json({
    token: signToken(user.id),
    user: toUser(user),
  });
});

// GET /api/auth/me
authRouter.get('/me', requireAuth, async (req, res) => {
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

// POST /api/auth/forgot-password  { email }
// Creates a 6-digit code valid for 15 minutes.
// Sends email via SMTP.
authRouter.post('/forgot-password', async (req, res) => {
  const cleanEmail = String(req.body?.email || '').trim().toLowerCase();
  if (!cleanEmail || !EMAIL_RE.test(cleanEmail)) {
    return res
      .status(400)
      .json({ error: t(req, 'Enter a valid email', 'Entre un e-mail valide') });
  }

  const userResult = await pool.query(
    'SELECT id FROM users WHERE email = $1',
    [cleanEmail],
  );
  if (userResult.rows.length === 0) {
    // Same message either way, so the email list is not exposed.
    return res.json({
      message: t(
        req,
        'If the email exists, you will receive a recovery code',
        'Si l’e-mail existe, tu recevras un code de récupération',
      ),
    });
  }

  const code = String(randomInt(0, 1000000)).padStart(6, '0');
  const expiresAt = new Date(Date.now() + 15 * 60 * 1000).toISOString();
  await pool.query(
    `INSERT INTO password_resets (email, code, expires_at)
     VALUES ($1, $2, $3)
     ON CONFLICT (email) DO UPDATE SET
       code = EXCLUDED.code,
       expires_at = EXCLUDED.expires_at`,
    [cleanEmail, code, expiresAt],
  );

  // Send email via SMTP
  await transporter.sendMail({
    from: `"Kasani Fish" <${process.env.SMTP_USER}>`,
    to: cleanEmail,
    subject: t(req, 'Password recovery code', 'Code de récupération de mot de passe'),
    text: `Your 6-digit recovery code is: ${code}. It expires in 15 minutes.`,
    html: `<p>Your 6-digit recovery code is: <strong>${code}</strong>. It expires in 15 minutes.</p>`,
  });

  return res.json({
    message: t(
      req,
      'If the email exists, you will receive a recovery code',
      'Si l’e-mail existe, tu recevras un code de récupération',
    ),
  });
});

// POST /api/auth/reset-password  { email, code, newPassword }
authRouter.post('/reset-password', async (req, res) => {
  const cleanEmail = String(req.body?.email || '').trim().toLowerCase();
  const code = String(req.body?.code || '').trim();
  const newPassword = String(req.body?.newPassword || '');

  if (!cleanEmail || !code || !newPassword) {
    return res
      .status(400)
      .json({ error: t(req, 'Complete all fields', 'Remplis tous les champs') });
  }
  if (newPassword.length < 6) {
    return res.status(400).json({
      error: t(
        req,
        'Password must be at least 6 characters',
        'Le mot de passe doit contenir au moins 6 caractères',
      ),
    });
  }

  const resetResult = await pool.query(
    'SELECT * FROM password_resets WHERE email = $1',
    [cleanEmail],
  );
  const row = resetResult.rows[0];
  if (!row || row.code !== code) {
    return res
      .status(400)
      .json({ error: t(req, 'Wrong code', 'Code incorrect') });
  }
  if (new Date(row.expires_at).getTime() < Date.now()) {
    await pool.query('DELETE FROM password_resets WHERE email = $1', [
      cleanEmail,
    ]);
    return res.status(400).json({
      error: t(
        req,
        'The code expired, request a new one',
        'Le code a expiré, demande-en un nouveau',
      ),
    });
  }

  const passwordHash = bcrypt.hashSync(newPassword, 10);
  await pool.query('UPDATE users SET password_hash = $1 WHERE email = $2', [
    passwordHash,
    cleanEmail,
  ]);
  await pool.query('DELETE FROM password_resets WHERE email = $1', [
    cleanEmail,
  ]);

  return res.json({
    message: t(req, 'Password updated', 'Mot de passe mis à jour'),
  });
});