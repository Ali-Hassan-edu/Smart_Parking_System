import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listPredictions,
  getPrediction,
} from './prediction.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator"]));

router.get('/', listPredictions);
router.get('/:facilityId', getPrediction);

export default router;
