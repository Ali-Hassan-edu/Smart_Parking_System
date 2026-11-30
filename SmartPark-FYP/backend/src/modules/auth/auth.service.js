import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import mongoose from 'mongoose';
import { HttpError } from '../../http/http_error.js';
import { loadConfig } from '../../config/env.js';
import { User, publicUser } from '../users/user.model.js';

const PRIVILEGED = new Set(['operator', 'administrator', 'admin']);

function requireSecret() {
  const config = loadConfig();
  if (!config.jwtSecret) {
    throw new HttpError(500, 'SERVER_MISCONFIGURED', 'JWT_SECRET is not configured.');
  }
  return config;
}

function ensureDatabase() {
  if (mongoose.connection.readyState !== 1) {
    throw new HttpError(503, 'DATABASE_UNAVAILABLE', 'MongoDB is not connected.');
  }
}

export async function registerDriver({ email, password, fullName, role }) {
  ensureDatabase();
  if (role && PRIVILEGED.has(String(role).toLowerCase())) {
    throw new HttpError(403, 'FORBIDDEN', 'Public registration can create driver accounts only.');
  }
  if (role && String(role).toLowerCase() !== 'driver') {
    throw new HttpError(403, 'FORBIDDEN', 'Public registration can create driver accounts only.');
  }
  const existing = await User.findOne({ email: String(email).toLowerCase() });
  if (existing) {
    throw new HttpError(409, 'EMAIL_IN_USE', 'An account with this email already exists.');
  }
  const passwordHash = await bcrypt.hash(password, 12);
  const user = await User.create({
    email,
    fullName,
    passwordHash,
    role: 'driver',
    status: 'active',
  });
  return issueSession(user);
}

export async function login({ email, password }) {
  ensureDatabase();
  const user = await User.findOne({ email: String(email).toLowerCase() }).select('+passwordHash');
  if (!user) {
    throw new HttpError(401, 'INVALID_CREDENTIALS', 'Email or password is incorrect.');
  }
  const matches = await bcrypt.compare(password, user.passwordHash);
  if (!matches) {
    throw new HttpError(401, 'INVALID_CREDENTIALS', 'Email or password is incorrect.');
  }
  if (user.status === 'blocked') {
    throw new HttpError(403, 'ACCOUNT_BLOCKED', 'This account is blocked.');
  }
  return issueSession(user);
}

export function issueSession(user) {
  const config = requireSecret();
  const token = jwt.sign(
    { sub: String(user._id), role: user.role },
    config.jwtSecret,
    { expiresIn: config.jwtExpiresIn },
  );
  const decoded = jwt.decode(token);
  return {
    token,
    expiresAt: new Date(decoded.exp * 1000).toISOString(),
    user: publicUser(user),
  };
}

export async function createPrivilegedUser({ email, password, fullName, role }) {
  ensureDatabase();
  if (!password || String(password).length < 8) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'Password must be at least 8 characters.');
  }
  if (!['operator', 'administrator'].includes(role)) {
    throw new HttpError(400, 'INVALID_ROLE', 'Administrators can create operator or administrator accounts.');
  }
  const existing = await User.findOne({ email: String(email).toLowerCase() });
  if (existing) {
    throw new HttpError(409, 'EMAIL_IN_USE', 'An account with this email already exists.');
  }
  const passwordHash = await bcrypt.hash(password, 12);
  const user = await User.create({ email, fullName, passwordHash, role, status: 'active' });
  return publicUser(user);
}

export async function setAccountStatus(userId, status) {
  if (!['active', 'blocked'].includes(status)) {
    throw new HttpError(400, 'INVALID_STATUS', 'Status must be active or blocked.');
  }
  const user = await User.findByIdAndUpdate(userId, { status }, { returnDocument: 'after' });
  if (!user) {
    throw new HttpError(404, 'USER_NOT_FOUND', 'User was not found.');
  }
  return publicUser(user);
}
