import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listSensors,
  getSensor,
  listSensorReadings,
  recalibrateSensor,
} from './sensor.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator","operator"]));

router.get('/', listSensors);
router.get('/:sensorId', getSensor);
router.get('/:sensorId/readings', listSensorReadings);
router.post('/:sensorId/recalibrate', recalibrateSensor);

export default router;
