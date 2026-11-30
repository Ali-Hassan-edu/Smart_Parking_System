import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  getReceipt,
} from './receipt.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator"]));

router.get('/:receiptId', getReceipt);

export default router;
