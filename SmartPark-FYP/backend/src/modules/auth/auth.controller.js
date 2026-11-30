import { body, validationResult } from 'express-validator';
import { asyncHandler } from '../../http/async_handler.js';
import { HttpError } from '../../http/http_error.js';
import { login as loginAccount, registerDriver } from './auth.service.js';
import { publicUser, User } from '../users/user.model.js';

function checked(req) {
  const errors = validationResult(req);
  if (!errors.isEmpty()) {
    throw new HttpError(400, 'VALIDATION_ERROR', 'The request is invalid.', errors.array().map((item) => item.msg));
  }
}

export const registerRules = [
  body('email').isEmail().withMessage('A valid email is required.'),
  body('password').isString().isLength({ min: 8 }).withMessage('Password must be at least 8 characters.'),
  body('fullName').isString().trim().isLength({ min: 1 }).withMessage('Full name is required.'),
];

export const loginRules = [
  body('email').isEmail().withMessage('A valid email is required.'),
  body('password').isString().notEmpty().withMessage('Password is required.'),
];

export const register = asyncHandler(async (req, res) => {
  checked(req);
  const session = await registerDriver(req.body);
  res.status(201).json({ success: true, data: session });
});

export const login = asyncHandler(async (req, res) => {
  checked(req);
  const session = await loginAccount(req.body);
  res.status(200).json({ success: true, data: session });
});

export const currentUser = asyncHandler(async (req, res) => {
  const user = await User.findById(req.user.id);
  res.status(200).json({ success: true, data: publicUser(user) });
});

export const logout = asyncHandler(async (_req, res) => {
  res.status(200).json({
    success: true,
    data: { loggedOut: true },
  });
});

export { notImplemented as forgotPassword } from '../../middleware/not_implemented.js';
export { notImplemented as verifyOtp } from '../../middleware/not_implemented.js';
export { notImplemented as resetPassword } from '../../middleware/not_implemented.js';
