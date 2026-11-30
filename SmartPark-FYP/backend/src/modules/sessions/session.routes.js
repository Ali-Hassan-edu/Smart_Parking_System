import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listSessions,
  listActiveSessions,
  getSession,
  checkoutSession,
} from './session.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator","operator"]));

router.get('/', listSessions);
router.get('/active', listActiveSessions);
router.get('/:sessionId', getSession);
router.post('/:sessionId/checkout', checkoutSession);

export default router;
