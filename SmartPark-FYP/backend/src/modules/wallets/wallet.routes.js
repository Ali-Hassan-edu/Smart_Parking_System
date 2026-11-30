import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  getWallet,
  topUpDemoFunds,
  listWalletTransactions,
} from './wallet.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator"]));

router.get('/', getWallet);
router.post('/top-up', topUpDemoFunds);
router.get('/transactions', listWalletTransactions);

export default router;
