import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listAuditLogs,
} from './audit.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listAuditLogs);

export default router;
