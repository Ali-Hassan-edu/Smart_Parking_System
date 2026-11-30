import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listZones,
  createZone,
  updateZone,
} from './zone.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/', listZones);
router.post('/', createZone);
router.patch('/:zoneId', updateZone);

export default router;
