import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  estimateFee,
  getBillingSummary,
} from './billing.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator","operator"]));

router.post('/estimate', estimateFee);
router.get('/:sessionId', getBillingSummary);

export default router;
