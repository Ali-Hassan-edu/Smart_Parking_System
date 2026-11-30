import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listAlerts,
  getAlert,
  acknowledgeAlert,
} from './alert.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator","operator"]));

router.get('/', listAlerts);
router.get('/:alertId', getAlert);
router.patch('/:alertId', acknowledgeAlert);

export default router;
