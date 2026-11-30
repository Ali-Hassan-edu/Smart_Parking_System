import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import { create as createFacility, update as updateFacility } from '../facilities/facility.controller.js';
import { create as createSlot, update as updateSlot } from '../slots/slot.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(['administrator']));
router.post('/facilities', createFacility);
router.patch('/facilities/:facilityId', updateFacility);
router.post('/slots', createSlot);
router.patch('/slots/:slotId', updateSlot);

export default router;
