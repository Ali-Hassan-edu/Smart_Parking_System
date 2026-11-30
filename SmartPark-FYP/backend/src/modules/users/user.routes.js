import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listUsers,
  createUser,
  getUser,
  updateUser,
} from './user.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listUsers);
router.post('/', createUser);
router.get('/:userId', getUser);
router.patch('/:userId', updateUser);

export default router;
