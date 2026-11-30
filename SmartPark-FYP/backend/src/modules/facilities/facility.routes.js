import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import { create, getOne, list, slots, update } from './facility.controller.js';

const router = Router();
const readers = ['driver', 'operator', 'administrator'];

router.get('/', authenticate, authorize(readers), list);
router.get('/:facilityId/slots', authenticate, authorize(readers), slots);
router.get('/:facilityId', authenticate, authorize(readers), getOne);
router.post('/', authenticate, authorize(['administrator']), create);
router.patch('/:facilityId', authenticate, authorize(['administrator']), update);

export default router;
