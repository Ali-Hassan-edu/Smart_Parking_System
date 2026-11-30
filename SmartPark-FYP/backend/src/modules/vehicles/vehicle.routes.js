import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import { create, getOne, list, remove, update } from './vehicle.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(['driver', 'administrator', 'operator']));
router.get('/', list);
router.post('/', create);
router.get('/:vehicleId', getOne);
router.patch('/:vehicleId', update);
router.delete('/:vehicleId', remove);

export default router;
