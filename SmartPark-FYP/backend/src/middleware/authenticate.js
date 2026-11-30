import jwt from 'jsonwebtoken';
import { fail } from './respond.js';
import { loadConfig } from '../config/env.js';
import { User } from '../modules/users/user.model.js';

export async function authenticate(req, res, next) {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7).trim() : '';
  if (!token) {
    fail(res, 401, 'UNAUTHENTICATED', 'Authentication is required.');
    return;
  }
  const config = loadConfig();
  if (!config.jwtSecret) {
    fail(res, 500, 'SERVER_MISCONFIGURED', 'JWT_SECRET is not configured.');
    return;
  }
  try {
    const payload = jwt.verify(token, config.jwtSecret);
    const user = await User.findById(payload.sub);
    if (!user) {
      fail(res, 401, 'UNAUTHENTICATED', 'The session is no longer valid.');
      return;
    }
    if (user.status === 'blocked') {
      fail(res, 403, 'ACCOUNT_BLOCKED', 'This account is blocked.');
      return;
    }
    req.user = { id: String(user._id), role: user.role, email: user.email, fullName: user.fullName };
    next();
  } catch (error) {
    if (error.name === 'TokenExpiredError') {
      fail(res, 401, 'TOKEN_EXPIRED', 'The access token has expired.');
      return;
    }
    fail(res, 401, 'UNAUTHENTICATED', 'The access token is invalid.');
  }
}
