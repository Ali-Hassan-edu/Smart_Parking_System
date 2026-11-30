import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import { byBooking, getOne, validate } from './ticket.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(['driver', 'administrator', 'operator']));
router.get('/booking/:bookingId', byBooking);
router.post('/validate', authorize(['administrator', 'operator']), validate);
router.get('/:ticketId', getOne);

export default router;
