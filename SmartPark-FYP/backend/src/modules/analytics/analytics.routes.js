import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  occupancyAnalytics,
  revenueAnalytics,
  utilizationAnalytics,
  peakHourAnalytics,
} from './analytics.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["administrator"]));

router.get('/occupancy', occupancyAnalytics);
router.get('/revenue', revenueAnalytics);
router.get('/utilization', utilizationAnalytics);
router.get('/peak-hours', peakHourAnalytics);

export default router;
