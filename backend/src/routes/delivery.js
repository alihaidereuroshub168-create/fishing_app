import { Router } from 'express';

import { pool } from '../db.js';
import { langOf, localOut } from '../i18n.js';

export const deliveryRouter = Router();

// GET /api/locals
deliveryRouter.get('/locals', async (req, res) => {
  const lang = langOf(req);
  const result = await pool.query('SELECT * FROM locals ORDER BY id');
  return res.json({ locals: result.rows.map((r) => localOut(r, lang)) });
});

// GET /api/time-slots
deliveryRouter.get('/time-slots', async (_req, res) => {
  const result = await pool.query(
    'SELECT id, label FROM time_slots ORDER BY id',
  );
  return res.json({
    timeSlots: result.rows.map((r) => ({ id: String(r.id), label: r.label })),
  });
});
