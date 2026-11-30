import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listPayments,
  createPayment,
  getPayment,
  refundPayment,
} from './payment.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator"]));

router.get('/', listPayments);
router.post('/', createPayment);
router.get('/:paymentId', getPayment);
router.post('/:paymentId/refund', refundPayment);

export default router;
