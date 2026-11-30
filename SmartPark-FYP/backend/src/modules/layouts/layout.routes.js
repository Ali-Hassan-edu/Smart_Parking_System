import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listLayouts,
  saveLayout,
  getLayout,
} from './layout.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listLayouts);
router.post('/', saveLayout);
router.get('/:layoutId', getLayout);

export default router;
