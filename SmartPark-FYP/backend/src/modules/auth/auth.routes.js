import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import {
  currentUser,
  forgotPassword,
  login,
  loginRules,
  logout,
  register,
  registerRules,
  resetPassword,
  verifyOtp,
} from './auth.controller.js';

const router = Router();

router.post('/register', registerRules, register);
router.post('/login', loginRules, login);
router.get('/me', authenticate, currentUser);
router.post('/logout', authenticate, logout);
router.post('/forgot-password', forgotPassword);
router.post('/verify-otp', verifyOtp);
router.post('/reset-password', resetPassword);

export default router;
