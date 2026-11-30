import { Router } from 'express';
import authRoutes from './modules/auth/auth.routes.js';
import userRoutes from './modules/users/user.routes.js';
import roleRoutes from './modules/roles/role.routes.js';
import vehicleRoutes from './modules/vehicles/vehicle.routes.js';
import facilityRoutes from './modules/facilities/facility.routes.js';
import floorRoutes from './modules/floors/floor.routes.js';
import zoneRoutes from './modules/zones/zone.routes.js';
import slotRoutes from './modules/slots/slot.routes.js';
import layoutRoutes from './modules/layouts/layout.routes.js';
import bookingRoutes from './modules/bookings/booking.routes.js';
import ticketRoutes from './modules/tickets/ticket.routes.js';
import sessionRoutes from './modules/sessions/session.routes.js';
import gateRoutes from './modules/gates/gate.routes.js';
import pricingRoutes from './modules/pricing/pricing.routes.js';
import billingRoutes from './modules/billing/billing.routes.js';
import paymentRoutes from './modules/payments/payment.routes.js';
import walletRoutes from './modules/wallets/wallet.routes.js';
import receiptRoutes from './modules/receipts/receipt.routes.js';
import historyRoutes from './modules/history/history.routes.js';
import notificationRoutes from './modules/notifications/notification.routes.js';
import sensorRoutes from './modules/sensors/sensor.routes.js';
import diagnosticRoutes from './modules/diagnostics/diagnostic.routes.js';
import alertRoutes from './modules/alerts/alert.routes.js';
import analyticsRoutes from './modules/analytics/analytics.routes.js';
import predictionRoutes from './modules/predictions/prediction.routes.js';
import reportRoutes from './modules/reports/report.routes.js';
import settingRoutes from './modules/settings/setting.routes.js';
import auditRoutes from './modules/audit/audit.routes.js';
import { receiveDeviceEvent } from './gateway/device_gateway.js';
import { validateEnvelope } from './gateway/event_validator.js';
import { authenticate } from './middleware/authenticate.js';
import { authorize } from './middleware/authorize.js';
import simulatorRoutes from './simulator/simulator.routes.js';
import adminRoutes from './modules/admin/admin.routes.js';

export const apiRouter = Router();

apiRouter.get('/health', (_req, res) => {
  res.redirect(307, '/health');
});

apiRouter.use('/auth', authRoutes);
apiRouter.use('/users', userRoutes);
apiRouter.use('/roles', roleRoutes);
apiRouter.use('/vehicles', vehicleRoutes);
apiRouter.use('/facilities', facilityRoutes);
apiRouter.use('/floors', floorRoutes);
apiRouter.use('/zones', zoneRoutes);
apiRouter.use('/slots', slotRoutes);
apiRouter.use('/layouts', layoutRoutes);
apiRouter.use('/bookings', bookingRoutes);
apiRouter.use('/tickets', ticketRoutes);
apiRouter.use('/sessions', sessionRoutes);
apiRouter.use('/gates', gateRoutes);
apiRouter.use('/pricing', pricingRoutes);
apiRouter.use('/billing', billingRoutes);
apiRouter.use('/payments', paymentRoutes);
apiRouter.use('/wallets', walletRoutes);
apiRouter.use('/receipts', receiptRoutes);
apiRouter.use('/history', historyRoutes);
apiRouter.use('/notifications', notificationRoutes);
apiRouter.use('/sensors', sensorRoutes);
apiRouter.use('/diagnostics', diagnosticRoutes);
apiRouter.use('/alerts', alertRoutes);
apiRouter.use('/analytics', analyticsRoutes);
apiRouter.use('/predictions', predictionRoutes);
apiRouter.use('/reports', reportRoutes);
apiRouter.use('/settings', settingRoutes);
apiRouter.use('/audit', auditRoutes);
function rejectInvalidEnvelope(req, res, next) {
  const error = validateEnvelope(req.body);
  if (!error || error.valid === false) {
    res.status(400).json({ success: false, error });
    return;
  }
  next();
}

apiRouter.use('/admin', adminRoutes);
apiRouter.post(
  '/gateway/events',
  rejectInvalidEnvelope,
  authenticate,
  authorize(['operator', 'administrator']),
  receiveDeviceEvent,
);
apiRouter.use('/simulator', simulatorRoutes);
