import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listReports,
  requestReport,
  listExports,
} from './report.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listReports);
router.post('/', requestReport);
router.get('/exports', listExports);

export default router;
