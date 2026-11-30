import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listHistory,
  getHistory,
} from './history.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator"]));

router.get('/', listHistory);
router.get('/:historyId', getHistory);

export default router;
