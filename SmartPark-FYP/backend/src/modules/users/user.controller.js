import { asyncHandler } from '../../http/async_handler.js';
import { HttpError } from '../../http/http_error.js';
import { createPrivilegedUser, setAccountStatus } from '../auth/auth.service.js';
import { publicUser, User } from './user.model.js';

export const listUsers = asyncHandler(async (_req, res) => {
  const users = await User.find().sort({ email: 1 });
  res.status(200).json({ success: true, data: users.map((user) => publicUser(user)) });
});

export const createUser = asyncHandler(async (req, res) => {
  const user = await createPrivilegedUser(req.body);
  res.status(201).json({ success: true, data: user });
});

export const getUser = asyncHandler(async (req, res) => {
  const user = await User.findById(req.params.userId);
  if (!user) {
    throw new HttpError(404, 'USER_NOT_FOUND', 'User was not found.');
  }
  res.status(200).json({ success: true, data: publicUser(user) });
});

export const updateUser = asyncHandler(async (req, res) => {
  const user = await setAccountStatus(req.params.userId, req.body.status);
  res.status(200).json({ success: true, data: user });
});
