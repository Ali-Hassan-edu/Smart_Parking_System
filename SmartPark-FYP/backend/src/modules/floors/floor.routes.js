import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listFloors,
  createFloor,
  updateFloor,
} from './floor.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listFloors);
router.post('/', createFloor);
router.patch('/:floorId', updateFloor);

export default router;
