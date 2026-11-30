import { Router } from 'express';
import { authenticate } from '../middleware/authenticate.js';
import { authorize } from '../middleware/authorize.js';
import { pauseSimulator, simulatorStatus, startSimulator } from './simulator.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(['administrator', 'operator']));
router.get('/status', simulatorStatus);
router.post('/start', startSimulator);
router.post('/pause', pauseSimulator);

export default router;
