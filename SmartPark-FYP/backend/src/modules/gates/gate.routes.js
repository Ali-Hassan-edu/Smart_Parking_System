import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listGates,
  listGateLogs,
  authorizeEntry,
  authorizeExit,
  verifyTicket,
} from './gate.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator","operator"]));

router.get('/', listGates);
router.get('/logs', listGateLogs);
router.post('/entry', authorizeEntry);
router.post('/exit', authorizeExit);
router.post('/verify', verifyTicket);

export default router;
