import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import { create, getOne, list, update } from './slot.controller.js';

const router = Router();
const readers = ['driver', 'operator', 'administrator'];

router.get('/', authenticate, authorize(readers), list);
router.get('/:slotId', authenticate, authorize(readers), getOne);
router.post('/', authenticate, authorize(['administrator']), create);
router.patch('/:slotId', authenticate, authorize(['administrator']), update);

export default router;
