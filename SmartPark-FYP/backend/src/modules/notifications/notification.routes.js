import { Router } from 'express';
import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
import {
  listNotifications,
  markNotificationRead,
} from './notification.controller.js';

const router = Router();

router.use(authenticate);
router.use(authorize(["driver","administrator","operator"]));

router.get('/', listNotifications);
router.patch('/:notificationId/read', markNotificationRead);

export default router;
