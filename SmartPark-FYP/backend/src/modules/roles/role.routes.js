import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listRoles,
  listPermissions,
} from './role.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listRoles);
router.get('/permissions', listPermissions);

export default router;
