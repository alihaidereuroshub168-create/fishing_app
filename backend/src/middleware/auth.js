import jwt from 'jsonwebtoken';

import { JWT_SECRET } from '../auth-config.js';
import { t } from '../i18n.js';

/// Reads "Authorization: Bearer <token>" and sets req.userId.
export function requireAuth(req, res, next) {
  const header = req.headers.authorization || '';
  const [scheme, token] = header.split(' ');

  if (scheme !== 'Bearer' || !token) {
    return res
      .status(401)
      .json({ error: t(req, 'Token required', 'Jeton requis') });
  }

  try {
    const payload = jwt.verify(token, JWT_SECRET);
    req.userId = Number(payload.sub);
    return next();
  } catch {
    return res.status(401).json({
      error: t(req, 'Invalid or expired token', 'Jeton invalide ou expiré'),
    });
  }
}
