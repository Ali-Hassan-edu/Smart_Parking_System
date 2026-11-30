import jwt from 'jsonwebtoken';
import { loadConfig } from '../config/env.js';
import { User } from '../modules/users/user.model.js';

export async function authorizeSocket(socket, next) {
  try {
    const config = loadConfig();
    const token = socket.handshake.auth?.token;
    if (!config.jwtSecret || !token) {
      next(new Error('UNAUTHENTICATED'));
      return;
    }
    const payload = jwt.verify(token, config.jwtSecret);
    const user = await User.findById(payload.sub);
    if (!user || user.status === 'blocked') {
      next(new Error('UNAUTHENTICATED'));
      return;
    }
    socket.data.user = { id: String(user._id), role: user.role };
    next();
  } catch {
    next(new Error('UNAUTHENTICATED'));
  }
}
