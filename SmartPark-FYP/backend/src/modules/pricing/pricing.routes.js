import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listPricingRules,
  createPricingRule,
  previewPrice,
  updatePricingRule,
} from './pricing.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listPricingRules);
router.post('/', createPricingRule);
router.post('/preview', previewPrice);
router.patch('/:ruleId', updatePricingRule);

export default router;
