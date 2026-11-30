import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import { availability, cancel, create, extend, getOne, list } from './booking.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(['driver', 'administrator', 'operator']));
router.get('/', list);
router.post('/', create);
router.post('/availability', availability);
router.get('/:bookingId', getOne);
router.post('/:bookingId/cancel', cancel);
router.post('/:bookingId/extend', extend);

export default router;
