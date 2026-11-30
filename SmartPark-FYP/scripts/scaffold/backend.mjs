import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = join(fileURLToPath(new URL('.', import.meta.url)), '..', '..');
const backend = join(root, 'backend');
const files = new Map();

function add(path, contents) {
  files.set(path, contents.endsWith('\n') ? contents : `${contents}\n`);
}

const modules = [
  {
    folder: 'auth',
    file: 'auth',
    model: 'AuthAccount',
    collection: 'users',
    public: true,
    fields: `email: { type: String, required: true, lowercase: true, trim: true },
    passwordHash: { type: String, required: true },
    role: { type: String, required: true },
    status: { type: String, required: true, default: 'active' }`,
    handlers: [
      ['post', '/register', 'register'],
      ['post', '/login', 'login'],
      ['post', '/forgot-password', 'forgotPassword'],
      ['post', '/verify-otp', 'verifyOtp'],
      ['post', '/reset-password', 'resetPassword'],
    ],
  },
  {
    folder: 'users',
    file: 'user',
    model: 'User',
    collection: 'users',
    roles: ['administrator'],
    fields: `email: { type: String, required: true, lowercase: true, trim: true },
    fullName: { type: String, required: true },
    role: { type: String, required: true },
    status: { type: String, required: true, default: 'active' }`,
    handlers: [
      ['get', '/', 'listUsers'],
      ['post', '/', 'createUser'],
      ['get', '/:userId', 'getUser'],
      ['patch', '/:userId', 'updateUser'],
    ],
  },
  {
    folder: 'roles',
    file: 'role',
    model: 'Role',
    collection: 'roles',
    roles: ['administrator'],
    fields: `name: { type: String, required: true },
    permissions: { type: [String], default: [] }`,
    handlers: [
      ['get', '/', 'listRoles'],
      ['get', '/permissions', 'listPermissions'],
    ],
  },
  {
    folder: 'vehicles',
    file: 'vehicle',
    model: 'Vehicle',
    collection: 'vehicles',
    roles: ['driver', 'administrator'],
    fields: `userId: { type: String, required: true },
    plateNumber: { type: String, required: true },
    type: { type: String, required: true },
    label: { type: String, default: '' }`,
    handlers: [
      ['get', '/', 'listVehicles'],
      ['post', '/', 'createVehicle'],
      ['get', '/:vehicleId', 'getVehicle'],
      ['patch', '/:vehicleId', 'updateVehicle'],
      ['delete', '/:vehicleId', 'deleteVehicle'],
    ],
  },
  {
    folder: 'facilities',
    file: 'facility',
    model: 'Facility',
    collection: 'facilities',
    roles: ['administrator'],
    fields: `name: { type: String, required: true },
    address: { type: String, default: '' },
    totalSlots: { type: Number, required: true, default: 0 }`,
    handlers: [
      ['get', '/', 'listFacilities'],
      ['post', '/', 'createFacility'],
      ['get', '/:facilityId', 'getFacility'],
      ['patch', '/:facilityId', 'updateFacility'],
    ],
  },
  {
    folder: 'floors',
    file: 'floor',
    model: 'Floor',
    collection: 'floors',
    roles: ['administrator'],
    fields: `facilityId: { type: String, required: true },
    name: { type: String, required: true },
    level: { type: Number, required: true }`,
    handlers: [
      ['get', '/', 'listFloors'],
      ['post', '/', 'createFloor'],
      ['patch', '/:floorId', 'updateFloor'],
    ],
  },
  {
    folder: 'zones',
    file: 'zone',
    model: 'Zone',
    collection: 'zones',
    roles: ['administrator'],
    fields: `facilityId: { type: String, required: true },
    floorId: { type: String, required: true },
    name: { type: String, required: true }`,
    handlers: [
      ['get', '/', 'listZones'],
      ['post', '/', 'createZone'],
      ['patch', '/:zoneId', 'updateZone'],
    ],
  },
  {
    folder: 'slots',
    file: 'slot',
    model: 'ParkingSlot',
    collection: 'parking_slots',
    roles: ['administrator', 'operator'],
    fields: `facilityId: { type: String, required: true },
    code: { type: String, required: true },
    slotType: { type: String, required: true },
    commercialStatus: { type: String, required: true, default: 'available' },
    occupancyStatus: { type: String, required: true, default: 'empty' },
    sensorHealthStatus: { type: String, required: true, default: 'unknown' }`,
    handlers: [
      ['get', '/', 'listSlots'],
      ['post', '/', 'createSlot'],
      ['get', '/:slotId', 'getSlot'],
      ['patch', '/:slotId', 'updateSlot'],
    ],
  },
  {
    folder: 'layouts',
    file: 'layout',
    model: 'ParkingLayout',
    collection: 'parking_layouts',
    roles: ['administrator'],
    fields: `facilityId: { type: String, required: true },
    name: { type: String, required: true },
    bayCount: { type: Number, required: true, default: 0 }`,
    handlers: [
      ['get', '/', 'listLayouts'],
      ['post', '/', 'saveLayout'],
      ['get', '/:layoutId', 'getLayout'],
    ],
  },
  {
    folder: 'bookings',
    file: 'booking',
    model: 'Booking',
    collection: 'bookings',
    roles: ['driver', 'administrator', 'operator'],
    fields: `userId: { type: String, required: true },
    vehicleId: { type: String, required: true },
    facilityId: { type: String, required: true },
    slotId: { type: String, required: true },
    status: { type: String, required: true },
    scheduledArrivalAt: { type: Date, required: true },
    scheduledDepartureAt: { type: Date, required: true },
    holdMinutes: { type: Number, required: true, default: 15 }`,
    handlers: [
      ['get', '/', 'listBookings'],
      ['post', '/', 'createBooking'],
      ['post', '/availability', 'checkAvailability'],
      ['get', '/:bookingId', 'getBooking'],
      ['post', '/:bookingId/cancel', 'cancelBooking'],
      ['post', '/:bookingId/extend', 'extendBooking'],
    ],
  },
  {
    folder: 'tickets',
    file: 'ticket',
    model: 'Ticket',
    collection: 'tickets',
    roles: ['driver', 'administrator', 'operator'],
    fields: `bookingId: { type: String, required: true },
    code: { type: String, required: true },
    status: { type: String, required: true, default: 'issued' },
    usedAt: { type: Date, default: null }`,
    handlers: [
      ['get', '/:ticketId', 'getTicket'],
      ['post', '/validate', 'validateTicket'],
    ],
  },
  {
    folder: 'sessions',
    file: 'session',
    model: 'ParkingSession',
    collection: 'parking_sessions',
    roles: ['driver', 'administrator', 'operator'],
    fields: `bookingId: { type: String, default: null },
    vehicleId: { type: String, required: true },
    slotId: { type: String, required: true },
    status: { type: String, required: true },
    enteredAt: { type: Date, default: null },
    exitedAt: { type: Date, default: null }`,
    handlers: [
      ['get', '/', 'listSessions'],
      ['get', '/active', 'listActiveSessions'],
      ['get', '/:sessionId', 'getSession'],
      ['post', '/:sessionId/checkout', 'checkoutSession'],
    ],
  },
  {
    folder: 'gates',
    file: 'gate',
    model: 'Gate',
    collection: 'gates',
    roles: ['administrator', 'operator'],
    fields: `facilityId: { type: String, required: true },
    code: { type: String, required: true },
    direction: { type: String, required: true },
    status: { type: String, required: true, default: 'closed' }`,
    handlers: [
      ['get', '/', 'listGates'],
      ['get', '/logs', 'listGateLogs'],
      ['post', '/entry', 'authorizeEntry'],
      ['post', '/exit', 'authorizeExit'],
      ['post', '/verify', 'verifyTicket'],
    ],
  },
  {
    folder: 'pricing',
    file: 'pricing',
    model: 'PricingRule',
    collection: 'pricing_rules',
    roles: ['administrator'],
    fields: `facilityId: { type: String, required: true },
    hourlyRateMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
    peakMultiplierBasisPoints: { type: Number, required: true, default: 10000 }`,
    handlers: [
      ['get', '/', 'listPricingRules'],
      ['post', '/', 'createPricingRule'],
      ['post', '/preview', 'previewPrice'],
      ['patch', '/:ruleId', 'updatePricingRule'],
    ],
  },
  {
    folder: 'billing',
    file: 'billing',
    model: 'FeeBreakdown',
    collection: 'payments',
    roles: ['driver', 'administrator', 'operator'],
    fields: `sessionId: { type: String, required: true },
    amountMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' }`,
    handlers: [
      ['post', '/estimate', 'estimateFee'],
      ['get', '/:sessionId', 'getBillingSummary'],
    ],
  },
  {
    folder: 'payments',
    file: 'payment',
    model: 'Payment',
    collection: 'payments',
    roles: ['driver', 'administrator'],
    fields: `sessionId: { type: String, required: true },
    walletId: { type: String, required: true },
    amountMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
    status: { type: String, required: true }`,
    handlers: [
      ['get', '/', 'listPayments'],
      ['post', '/', 'createPayment'],
      ['get', '/:paymentId', 'getPayment'],
      ['post', '/:paymentId/refund', 'refundPayment'],
    ],
  },
  {
    folder: 'wallets',
    file: 'wallet',
    model: 'Wallet',
    collection: 'wallets',
    roles: ['driver', 'administrator'],
    fields: `userId: { type: String, required: true },
    balanceMinor: { type: Number, required: true, default: 0 },
    currency: { type: String, required: true, default: 'USD' }`,
    handlers: [
      ['get', '/', 'getWallet'],
      ['post', '/top-up', 'topUpDemoFunds'],
      ['get', '/transactions', 'listWalletTransactions'],
    ],
  },
  {
    folder: 'receipts',
    file: 'receipt',
    model: 'Receipt',
    collection: 'receipts',
    roles: ['driver', 'administrator'],
    fields: `paymentId: { type: String, required: true },
    sessionId: { type: String, required: true },
    amountMinor: { type: Number, required: true },
    currency: { type: String, required: true, default: 'USD' },
    issuedAt: { type: Date, required: true }`,
    handlers: [['get', '/:receiptId', 'getReceipt']],
  },
  {
    folder: 'history',
    file: 'history',
    model: 'ParkingHistory',
    collection: 'parking_sessions',
    roles: ['driver', 'administrator'],
    fields: `userId: { type: String, required: true },
    sessionId: { type: String, required: true },
    facilityId: { type: String, required: true },
    completedAt: { type: Date, required: true }`,
    handlers: [
      ['get', '/', 'listHistory'],
      ['get', '/:historyId', 'getHistory'],
    ],
  },
  {
    folder: 'notifications',
    file: 'notification',
    model: 'Notification',
    collection: 'notifications',
    roles: ['driver', 'administrator', 'operator'],
    fields: `userId: { type: String, required: true },
    type: { type: String, required: true },
    title: { type: String, required: true },
    body: { type: String, required: true },
    readAt: { type: Date, default: null }`,
    handlers: [
      ['get', '/', 'listNotifications'],
      ['patch', '/:notificationId/read', 'markNotificationRead'],
    ],
  },
  {
    folder: 'sensors',
    file: 'sensor',
    model: 'Sensor',
    collection: 'sensors',
    roles: ['administrator', 'operator'],
    fields: `facilityId: { type: String, required: true },
    slotId: { type: String, required: true },
    deviceId: { type: String, required: true },
    healthStatus: { type: String, required: true, default: 'unknown' },
    lastHeartbeatAt: { type: Date, default: null }`,
    handlers: [
      ['get', '/', 'listSensors'],
      ['get', '/:sensorId', 'getSensor'],
      ['get', '/:sensorId/readings', 'listSensorReadings'],
      ['post', '/:sensorId/recalibrate', 'recalibrateSensor'],
    ],
  },
  {
    folder: 'diagnostics',
    file: 'diagnostic',
    model: 'SensorDiagnostic',
    collection: 'sensor_events',
    roles: ['administrator'],
    fields: `sensorId: { type: String, required: true },
    summary: { type: String, required: true },
    recordedAt: { type: Date, required: true }`,
    handlers: [['get', '/:sensorId', 'getDiagnostics']],
  },
  {
    folder: 'alerts',
    file: 'alert',
    model: 'Alert',
    collection: 'alerts',
    roles: ['administrator', 'operator'],
    fields: `facilityId: { type: String, required: true },
    severity: { type: String, required: true },
    message: { type: String, required: true },
    acknowledgedAt: { type: Date, default: null }`,
    handlers: [
      ['get', '/', 'listAlerts'],
      ['get', '/:alertId', 'getAlert'],
      ['patch', '/:alertId', 'acknowledgeAlert'],
    ],
  },
  {
    folder: 'analytics',
    file: 'analytics',
    model: 'AnalyticsSummary',
    collection: 'occupancy_snapshots',
    roles: ['administrator'],
    fields: `facilityId: { type: String, required: true },
    from: { type: Date, required: true },
    to: { type: Date, required: true },
    occupiedCount: { type: Number, required: true, default: 0 }`,
    handlers: [
      ['get', '/occupancy', 'occupancyAnalytics'],
      ['get', '/revenue', 'revenueAnalytics'],
      ['get', '/utilization', 'utilizationAnalytics'],
      ['get', '/peak-hours', 'peakHourAnalytics'],
    ],
  },
  {
    folder: 'predictions',
    file: 'prediction',
    model: 'Prediction',
    collection: 'predictions',
    roles: ['driver', 'administrator'],
    fields: `facilityId: { type: String, required: true },
    weekday: { type: Number, required: true },
    hour: { type: Number, required: true },
    predictedOccupied: { type: Number, required: true },
    confirmedOccupied: { type: Number, default: null }`,
    handlers: [
      ['get', '/', 'listPredictions'],
      ['get', '/:facilityId', 'getPrediction'],
    ],
  },
  {
    folder: 'reports',
    file: 'report',
    model: 'Report',
    collection: 'reports',
    roles: ['administrator'],
    fields: `facilityId: { type: String, required: true },
    title: { type: String, required: true },
    generatedAt: { type: Date, default: null }`,
    handlers: [
      ['get', '/', 'listReports'],
      ['post', '/', 'requestReport'],
      ['get', '/exports', 'listExports'],
    ],
  },
  {
    folder: 'settings',
    file: 'setting',
    model: 'Setting',
    collection: 'audit_logs',
    roles: ['administrator'],
    fields: `key: { type: String, required: true },
    value: { type: String, required: true }`,
    handlers: [
      ['get', '/', 'getSettings'],
      ['patch', '/', 'updateSettings'],
    ],
  },
  {
    folder: 'audit',
    file: 'audit',
    model: 'AuditLog',
    collection: 'audit_logs',
    roles: ['administrator'],
    fields: `actorId: { type: String, required: true },
    action: { type: String, required: true },
    entityType: { type: String, required: true },
    entityId: { type: String, required: true },
    recordedAt: { type: Date, required: true }`,
    handlers: [['get', '/', 'listAuditLogs']],
  },
];

add(
  'src/config/env.js',
  `export function loadConfig(env = process.env) {
  return {
    port: Number(env.PORT || 5000),
    nodeEnv: env.NODE_ENV || 'development',
    mongoUri: env.MONGODB_URI || '',
    jwtSecret: env.JWT_SECRET || '',
    jwtExpiresIn: env.JWT_EXPIRES_IN || '1h',
    corsOrigins: (env.CORS_ORIGINS || 'http://localhost:8080')
      .split(',')
      .map((origin) => origin.trim())
      .filter(Boolean),
    demoMode: env.DEMO_MODE === 'true',
  };
}
`,
);

add(
  'src/config/database.js',
  `import mongoose from 'mongoose';

export async function connectDatabase(uri) {
  if (!uri) {
    return { connected: false, reason: 'MONGODB_URI is empty' };
  }
  try {
    await mongoose.connect(uri, { serverSelectionTimeoutMS: 1500 });
    return { connected: true };
  } catch (error) {
    return { connected: false, reason: error.message };
  }
}
`,
);

add(
  'src/constants/http.js',
  `export const HTTP = {
  ok: 200,
  badRequest: 400,
  unauthorized: 401,
  notFound: 404,
  notImplemented: 501,
};
`,
);

add(
  'src/constants/roles.js',
  `export const ROLES = {
  driver: 'driver',
  operator: 'operator',
  administrator: 'administrator',
};
`,
);

add(
  'src/middleware/respond.js',
  `export function fail(res, status, code, message, details) {
  const error = { code, message };
  if (details) {
    error.details = details;
  }
  res.status(status).json({ success: false, error });
}
`,
);

add(
  'src/middleware/not_implemented.js',
  `import { fail } from './respond.js';

export function notImplemented(req, res) {
  fail(
    res,
    501,
    'NOT_IMPLEMENTED',
    req.method + ' ' + req.originalUrl + ' is not implemented in Phase 1.',
  );
}
`,
);

add(
  'src/middleware/authenticate.js',
  `import { fail } from './respond.js';

export function authenticate(_req, res) {
  fail(
    res,
    401,
    'UNAUTHENTICATED',
    'Authentication is not implemented. Access is denied.',
  );
}
`,
);

add(
  'src/middleware/authorize.js',
  `import { fail } from './respond.js';

export function authorize(requiredRoles = []) {
  return function deny(_req, res) {
    fail(
      res,
      401,
      'UNAUTHORIZED',
      'Authorization is not implemented. Access is denied.',
    );
    return requiredRoles;
  };
}
`,
);

add(
  'src/middleware/not_found.js',
  `import { fail } from './respond.js';

export function notFound(req, res) {
  fail(res, 404, 'NOT_FOUND', 'No route matches ' + req.method + ' ' + req.originalUrl + '.');
}
`,
);

add(
  'src/middleware/error_handler.js',
  `import { fail } from './respond.js';

export function errorHandler(error, _req, res, _next) {
  const status = error.statusCode || 500;
  fail(res, status, error.code || 'INTERNAL_ERROR', error.message || 'Unexpected error.');
}
`,
);

for (const mod of modules) {
  const base = `src/modules/${mod.folder}/${mod.file}`;
  add(
    `${base}.model.js`,
    `import mongoose from 'mongoose';

const schema = new mongoose.Schema(
  {
    ${mod.fields},
  },
  { timestamps: true, collection: '${mod.collection}' },
);

schema.set('toJSON', {
  versionKey: false,
  transform(_doc, ret) {
    ret.id = String(ret._id);
    delete ret._id;
    return ret;
  },
});

export const ${mod.model} =
  mongoose.models.${mod.model} || mongoose.model('${mod.model}', schema);
`,
  );
  add(
    `${base}.repository.js`,
    `import { ${mod.model} } from './${mod.file}.model.js';

export class ${mod.model}Repository {
  async execute() {
    if (${mod.model}.modelName !== '${mod.model}') {
      throw new Error('Unexpected ${mod.model} model.');
    }
    throw Object.assign(new Error('${mod.model}Repository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
`,
  );
  add(
    `${base}.service.js`,
    `import { ${mod.model}Repository } from './${mod.file}.repository.js';

export class ${mod.model}Service {
  constructor(repository = new ${mod.model}Repository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('${mod.model}Service is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
`,
  );
  add(
    `${base}.controller.js`,
    `export {
${mod.handlers.map((handler) => `  notImplemented as ${handler[2]},`).join('\n')}
} from '../../middleware/not_implemented.js';
`,
  );
  add(
    `${base}.validation.js`,
    `import { body } from 'express-validator';

export const ${mod.file}Rules = [
  body().custom(() => {
    throw new Error('${mod.model} validation is not mounted in Phase 1.');
  }),
];
`,
  );
  add(
    `${base}.constants.js`,
    `export const MODULE_NAME = '${mod.folder}';
export const PHASE = 1;
export const IMPLEMENTED = false;
`,
  );
  const guard = mod.public
    ? ''
    : `import { authenticate } from '../../middleware/authenticate.js';
import { authorize } from '../../middleware/authorize.js';
`;
  const uses = mod.public
    ? ''
    : `
router.use(authenticate);
router.use(authorize(${JSON.stringify(mod.roles)}));
`;
  add(
    `${base}.routes.js`,
    `import { Router } from 'express';
${guard}import {
${mod.handlers.map((handler) => `  ${handler[2]},`).join('\n')}
} from './${mod.file}.controller.js';

const router = Router();
${uses}
${mod.handlers.map((handler) => `router.${handler[0]}('${handler[1]}', ${handler[2]});`).join('\n')}

export default router;
`,
  );
}

add(
  'src/routes.js',
  `import { Router } from 'express';
${modules.map((mod) => `import ${mod.file}Routes from './modules/${mod.folder}/${mod.file}.routes.js';`).join('\n')}
import { receiveDeviceEvent } from './gateway/device_gateway.js';
import simulatorRoutes from './simulator/simulator.routes.js';

export const apiRouter = Router();

apiRouter.get('/health', (_req, res) => {
  res.status(200).json({
    success: true,
    data: {
      status: 'ok',
      service: 'smartpark-api',
      phase: 1,
      database: 'not-connected',
      authentication: 'not-implemented',
    },
  });
});

${modules.map((mod) => `apiRouter.use('/${mod.folder}', ${mod.file}Routes);`).join('\n')}
apiRouter.post('/gateway/events', receiveDeviceEvent);
apiRouter.use('/simulator', simulatorRoutes);
`,
);

add(
  'src/app.js',
  `import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import rateLimit from 'express-rate-limit';
import { apiRouter } from './routes.js';
import { notFound } from './middleware/not_found.js';
import { errorHandler } from './middleware/error_handler.js';

export function createApp(config = {}) {
  const app = express();
  app.disable('x-powered-by');
  app.use(helmet());
  app.use(cors({ origin: config.corsOrigins ?? ['http://localhost:8080'] }));
  app.use(express.json({ limit: '1mb' }));
  app.use(
    rateLimit({
      windowMs: 60_000,
      limit: 300,
      standardHeaders: true,
      legacyHeaders: false,
    }),
  );
  app.get('/health', (_req, res) => {
    res.status(200).json({
      success: true,
      data: {
        status: 'ok',
        service: 'smartpark-api',
        phase: 1,
        database: 'not-connected',
        authentication: 'not-implemented',
      },
    });
  });
  app.use('/api', apiRouter);
  app.use(notFound);
  app.use(errorHandler);
  return app;
}

export const app = createApp();
`,
);

add(
  'src/server.js',
  `import 'dotenv/config';
import http from 'node:http';
import { createApp } from './app.js';
import { loadConfig } from './config/env.js';
import { connectDatabase } from './config/database.js';
import { attachSocketServer } from './realtime/socket_server.js';
import { startJobs } from './jobs/job_registry.js';

const config = loadConfig();
const app = createApp({ corsOrigins: config.corsOrigins });
const server = http.createServer(app);
const jobs = startJobs();
const database = await connectDatabase(config.mongoUri);

attachSocketServer(server, { corsOrigins: config.corsOrigins });

server.listen(config.port, () => {
  console.log('SmartPark API listening on port ' + config.port);
  console.log(database.connected ? 'MongoDB connected.' : 'MongoDB not connected: ' + database.reason);
  console.log('Background jobs skipped: ' + jobs.skipped.join(', '));
});
`,
);

add(
  'src/gateway/event_validator.js',
  `const requiredFields = [
  'eventId',
  'eventType',
  'source',
  'facilityId',
  'deviceId',
  'timestamp',
  'sequence',
  'schemaVersion',
  'payload',
];

export function validateEnvelope(body) {
  const errors = [];
  if (!body || typeof body !== 'object' || Array.isArray(body)) {
    return { valid: false, errors: ['body must be an object'] };
  }
  for (const field of requiredFields) {
    if (body[field] === undefined || body[field] === null || body[field] === '') {
      errors.push(field + ' is required');
    }
  }
  if (body.payload !== undefined && (typeof body.payload !== 'object' || body.payload === null || Array.isArray(body.payload))) {
    errors.push('payload must be an object');
  }
  if (body.sequence !== undefined && !Number.isInteger(body.sequence)) {
    errors.push('sequence must be an integer');
  }
  if (typeof body.timestamp === 'string' && Number.isNaN(Date.parse(body.timestamp))) {
    errors.push('timestamp must be an ISO-8601 UTC string');
  }
  return { valid: errors.length === 0, errors };
}
`,
);

const gatewayThrow = [
  ['device_registry.js', 'registerDevice', 'Device registration'],
  ['event_router.js', 'routeEvent', 'Event routing'],
  ['event_processor.js', 'processDeviceEvent', 'Event processing'],
  ['event_deduplication.js', 'rememberEvent', 'Duplicate detection'],
  ['debounce_engine.js', 'considerReading', 'Occupancy debounce'],
  ['heartbeat_handler.js', 'recordHeartbeat', 'Heartbeat handling'],
  ['occupancy_handler.js', 'applyOccupancy', 'Occupancy changes'],
  ['gate_event_handler.js', 'applyGateEvent', 'Gate authorization'],
  ['sensor_health_handler.js', 'applySensorHealth', 'Sensor health changes'],
  ['stuck_sensor_detector.js', 'inspectSensor', 'Stuck sensor detection'],
  ['synchronization_handler.js', 'replayEvents', 'Offline replay'],
];

for (const [file, fn, label] of gatewayThrow) {
  add(
    `src/gateway/${file}`,
    `export function ${fn}() {
  throw Object.assign(new Error('${label} is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
`,
  );
}

add(
  'src/gateway/device_gateway.js',
  `import { fail } from '../middleware/respond.js';
import { validateEnvelope } from './event_validator.js';

export function receiveDeviceEvent(req, res) {
  const result = validateEnvelope(req.body);
  if (!result.valid) {
    fail(res, 400, 'INVALID_EVENT', 'Event envelope is invalid.', result.errors);
    return;
  }
  fail(
    res,
    501,
    'NOT_IMPLEMENTED',
    'Device events are validated only. Phase 1 does not accept them or change parking state.',
  );
}
`,
);

add(
  'src/simulator/simulation_clock.js',
  `export class SimulationClock {
  constructor(start = new Date('2026-01-01T00:00:00.000Z')) {
    this.now = new Date(start.toISOString());
    this.paused = true;
    this.speed = 1;
  }

  pause() {
    this.paused = true;
    return this.now;
  }

  resume() {
    this.paused = false;
    return this.now;
  }

  advance(milliseconds) {
    if (this.paused) {
      return this.now;
    }
    this.now = new Date(this.now.getTime() + milliseconds * this.speed);
    return this.now;
  }

  jumpTo(instant) {
    this.now = new Date(instant.toISOString());
    return this.now;
  }
}
`,
);

add(
  'src/simulator/simulation_config.js',
  `export const simulationConfig = {
  arrivalHoldMinutes: 15,
  confirmingReadings: 3,
  reflectionTargetMs: 2000,
  currency: 'USD',
  demoLayout: ['A-01', 'A-02', 'A-03', 'A-04', 'B-01', 'B-02'],
};
`,
);

add(
  'src/simulator/scenario_registry.js',
  `export const scenarios = [
  'normal_parking',
  'vehicle_entry',
  'vehicle_exit',
  'walk_in',
  'full_capacity',
  'booking_conflict',
  'no_show',
  'overstay',
  'invalid_ticket',
  'false_reading',
  'noisy_sensor',
  'offline_sensor',
  'stuck_sensor',
  'delayed_heartbeat',
  'offline_connection',
  'event_replay',
  'duplicate_event',
  'payment_failure',
].map((id) => ({ id, enabled: false }));

export function runScenario(id) {
  const scenario = scenarios.find((item) => item.id === id);
  if (!scenario) {
    throw new Error('Unknown scenario ' + id);
  }
  throw new Error('Scenario ' + id + ' is registered but not executable in Phase 1.');
}
`,
);

const simulatorThrow = [
  ['event_receiver.js', 'receiveSimulatedEvent'],
  ['virtual_device_manager.js', 'registerVirtualDevice'],
  ['scenario_generator.js', 'generateScenario'],
  ['fault_generator.js', 'injectFault'],
  ['mock_event_generator.js', 'generateMockEvent'],
  ['event_replay_service.js', 'replayQueuedEvents'],
];

for (const [file, fn] of simulatorThrow) {
  add(
    `src/simulator/${file}`,
    `export function ${fn}() {
  throw new Error('${fn} is not implemented in Phase 1 and does not change confirmed parking state.');
}
`,
  );
}

add(
  'src/simulator/simulator.service.js',
  `import { SimulationClock } from './simulation_clock.js';

export class SimulatorService {
  constructor(clock = new SimulationClock()) {
    this.clock = clock;
  }

  status() {
    return {
      running: false,
      paused: this.clock.paused,
      now: this.clock.now.toISOString(),
      authoritative: false,
    };
  }
}
`,
);

add(
  'src/simulator/simulator.controller.js',
  `import { SimulatorService } from './simulator.service.js';
import { notImplemented } from '../middleware/not_implemented.js';

const service = new SimulatorService();

export function simulatorStatus(_req, res) {
  res.status(200).json({ success: true, data: service.status() });
}

export const startSimulator = notImplemented;
export const pauseSimulator = notImplemented;
`,
);

add(
  'src/simulator/simulator.routes.js',
  `import { Router } from 'express';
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
`,
);

add(
  'src/realtime/socket_event_registry.js',
  `export const SOCKET_EVENTS = [
  'slot.updated',
  'booking.created',
  'booking.cancelled',
  'booking.expired',
  'booking.checked_in',
  'session.started',
  'session.updated',
  'session.completed',
  'gate.authorized',
  'gate.opened',
  'gate.closed',
  'sensor.reading',
  'sensor.heartbeat',
  'sensor.offline',
  'sensor.stuck',
  'sensor.recalibrated',
  'payment.completed',
  'payment.failed',
  'parking.full',
  'notification.created',
  'simulation.started',
  'simulation.paused',
  'simulation.resumed',
  'simulation.reset',
  'simulation.event_queued',
  'simulation.event_replayed',
];
`,
);

const eventGroups = {
  'parking_events.js': ['slot.updated', 'parking.full'],
  'booking_events.js': ['booking.created', 'booking.cancelled', 'booking.expired', 'booking.checked_in'],
  'session_events.js': ['session.started', 'session.updated', 'session.completed'],
  'gate_events.js': ['gate.authorized', 'gate.opened', 'gate.closed'],
  'sensor_events.js': ['sensor.reading', 'sensor.heartbeat', 'sensor.offline', 'sensor.stuck', 'sensor.recalibrated'],
  'payment_events.js': ['payment.completed', 'payment.failed'],
  'notification_events.js': ['notification.created'],
  'simulation_events.js': ['simulation.started', 'simulation.paused', 'simulation.resumed', 'simulation.reset', 'simulation.event_queued', 'simulation.event_replayed'],
};

for (const [file, names] of Object.entries(eventGroups)) {
  const exportName = file.replace('.js', '').replace(/_([a-z])/g, (_, letter) => letter.toUpperCase());
  add(
    `src/realtime/${file}`,
    `import { SOCKET_EVENTS } from './socket_event_registry.js';

export const ${exportName} = ${JSON.stringify(names)}.filter((name) => SOCKET_EVENTS.includes(name));
`,
  );
}

add(
  'src/realtime/socket_rooms.js',
  `export function facilityRoom(facilityId) {
  return 'facility:' + facilityId;
}

export const roomPolicy = {
  authenticated: false,
  note: 'Future rooms are facility-specific and require an authenticated socket. Phase 1 joins no rooms.',
};
`,
);

add(
  'src/realtime/socket_auth.js',
  `export function authorizeSocket(socket, next) {
  socket.disconnect(true);
  next(new Error('Socket authentication is not implemented. Connection refused.'));
}
`,
);

add(
  'src/realtime/socket_server.js',
  `import { Server } from 'socket.io';
import { authorizeSocket } from './socket_auth.js';

export function attachSocketServer(httpServer, options = {}) {
  const io = new Server(httpServer, {
    cors: { origin: options.corsOrigins ?? false },
  });
  io.use(authorizeSocket);
  return io;
}
`,
);

const jobs = [
  ['booking_expiry.job.js', 'bookingExpiryJob', 'booking_expiry'],
  ['overstay_detection.job.js', 'overstayDetectionJob', 'overstay_detection'],
  ['sensor_heartbeat.job.js', 'sensorHeartbeatJob', 'sensor_heartbeat'],
  ['stuck_sensor_detection.job.js', 'stuckSensorDetectionJob', 'stuck_sensor_detection'],
  ['occupancy_snapshot.job.js', 'occupancySnapshotJob', 'occupancy_snapshot'],
  ['prediction_generation.job.js', 'predictionGenerationJob', 'prediction_generation'],
  ['notification_dispatch.job.js', 'notificationDispatchJob', 'notification_dispatch'],
];

for (const [file, exportName, name] of jobs) {
  add(
    `src/jobs/${file}`,
    `export const ${exportName} = {
  name: '${name}',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('${name} is disabled in Phase 1 and must not mutate records.');
  },
};
`,
  );
}

add(
  'src/jobs/job_registry.js',
  `import { bookingExpiryJob } from './booking_expiry.job.js';
import { notificationDispatchJob } from './notification_dispatch.job.js';
import { occupancySnapshotJob } from './occupancy_snapshot.job.js';
import { overstayDetectionJob } from './overstay_detection.job.js';
import { predictionGenerationJob } from './prediction_generation.job.js';
import { sensorHeartbeatJob } from './sensor_heartbeat.job.js';
import { stuckSensorDetectionJob } from './stuck_sensor_detection.job.js';

export const jobs = [
  bookingExpiryJob,
  overstayDetectionJob,
  sensorHeartbeatJob,
  stuckSensorDetectionJob,
  occupancySnapshotJob,
  predictionGenerationJob,
  notificationDispatchJob,
];

export function startJobs() {
  const enabled = jobs.filter((job) => job.enabled);
  if (enabled.length > 0) {
    throw new Error('Refusing to start unfinished jobs: ' + enabled.map((job) => job.name).join(', '));
  }
  return { started: [], skipped: jobs.map((job) => job.name) };
}
`,
);

add(
  'src/services/password_service.js',
  `export async function hashPassword(plain) {
  if (typeof plain !== 'string' || plain.length === 0) {
    throw new Error('Password is required.');
  }
  throw new Error('Password hashing is not implemented in Phase 1. bcryptjs is installed for a later phase and no hash is stored.');
}
`,
);

add(
  'src/services/token_service.js',
  `export function signAccessToken() {
  throw new Error('JWT signing is not implemented in Phase 1. jsonwebtoken is installed for a later phase and no token is issued.');
}
`,
);

add(
  'src/utils/money.js',
  `export function assertMinorUnits(value) {
  if (!Number.isInteger(value)) {
    throw new Error('Money must be an integer number of minor currency units.');
  }
  return value;
}
`,
);

add(
  'src/validators/envelope.validator.js',
  `export { validateEnvelope } from '../gateway/event_validator.js';
`,
);

add(
  'src/seeds/demo_accounts.js',
  `export const demoAccounts = [
  {
    email: 'admin.local@smartpark.test',
    role: 'administrator',
    password: 'local-demo-only-not-a-real-password',
    note: 'Local demonstration account. Not a production credential.',
  },
  {
    email: 'operator.local@smartpark.test',
    role: 'operator',
    password: 'local-demo-only-not-a-real-password',
    note: 'Local demonstration account. Not a production credential.',
  },
  {
    email: 'driver.local@smartpark.test',
    role: 'driver',
    password: 'local-demo-only-not-a-real-password',
    note: 'Local demonstration account. Not a production credential.',
  },
];
`,
);

add(
  'src/seeds/seed.js',
  `export async function seedDatabase() {
  throw new Error('Database seeding is not implemented in Phase 1 and will not write records.');
}
`,
);

add(
  'tests/integration/api.test.js',
  `import request from 'supertest';
import { app } from '../../src/app.js';

describe('phase 1 API scaffold', () => {
  test('health reports a live process without claiming the database is connected', async () => {
    const response = await request(app).get('/health');
    expect(response.status).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.data.status).toBe('ok');
    expect(response.body.data.database).toBe('not-connected');
  });

  test('login is public and does not report success', async () => {
    const response = await request(app).post('/api/auth/login').send({ email: 'driver.local@smartpark.test', password: 'x' });
    expect(response.status).toBe(501);
    expect(response.body.success).not.toBe(true);
  });

  test('bookings fail closed before any handler runs', async () => {
    const response = await request(app).get('/api/bookings');
    expect(response.status).toBe(401);
    expect(response.body.success).toBe(false);
  });

  test('simulator controls fail closed', async () => {
    const response = await request(app).post('/api/simulator/start').send({});
    expect(response.status).toBe(401);
    expect(response.body.success).toBe(false);
  });
});
`,
);

add(
  'tests/gateway/envelope.test.js',
  `import request from 'supertest';
import { app } from '../../src/app.js';

const validEvent = {
  eventId: 'evt-demo-1',
  eventType: 'sensor.reading',
  source: 'flutter-simulator',
  facilityId: 'demo-facility',
  deviceId: 'sensor-a-01',
  timestamp: '2026-01-01T00:00:00.000Z',
  sequence: 1,
  schemaVersion: 1,
  payload: { occupied: true },
};

describe('device gateway', () => {
  test('rejects an envelope that is missing required fields', async () => {
    const response = await request(app).post('/api/gateway/events').send({ eventId: 'only-id' });
    expect(response.status).toBe(400);
    expect(response.body.success).toBe(false);
  });

  test('does not accept a structurally valid event', async () => {
    const response = await request(app).post('/api/gateway/events').send(validEvent);
    expect(response.status).toBe(501);
    expect(response.body.success).not.toBe(true);
  });
});
`,
);

add(
  'tests/unit/jobs.test.js',
  `import { jobs, startJobs } from '../../src/jobs/job_registry.js';

describe('background jobs', () => {
  test('registers every job as disabled and starts none', () => {
    expect(jobs.length).toBe(7);
    expect(jobs.every((job) => job.enabled === false)).toBe(true);
    expect(startJobs()).toEqual({
      started: [],
      skipped: jobs.map((job) => job.name),
    });
  });
});
`,
);

add(
  'tests/unit/clock.test.js',
  `import { SimulationClock } from '../../src/simulator/simulation_clock.js';

describe('simulation clock', () => {
  test('does not advance while paused', () => {
    const clock = new SimulationClock(new Date('2026-01-01T00:00:00.000Z'));
    clock.advance(60_000);
    expect(clock.now.toISOString()).toBe('2026-01-01T00:00:00.000Z');
  });

  test('advances by the speed multiplier after resume', () => {
    const clock = new SimulationClock(new Date('2026-01-01T00:00:00.000Z'));
    clock.resume();
    clock.speed = 2;
    clock.advance(60_000);
    expect(clock.now.toISOString()).toBe('2026-01-01T00:02:00.000Z');
  });
});
`,
);

add(
  'tests/simulation/scenarios.test.js',
  `import { runScenario, scenarios } from '../../src/simulator/scenario_registry.js';

describe('scenario registry', () => {
  test('lists the demonstration scenarios without enabling them', () => {
    expect(scenarios).toHaveLength(18);
    expect(scenarios.every((scenario) => scenario.enabled === false)).toBe(true);
  });

  test('running a scenario does not execute it', () => {
    expect(() => runScenario('normal_parking')).toThrow(/not executable/);
  });
});
`,
);

const skipped = [
  ['booking conflict prevention', 'tests/integration/booking_conflict.test.js'],
  ['back-to-back reservations', 'tests/integration/back_to_back.test.js'],
  ['fifteen-minute no-show expiration', 'tests/integration/no_show.test.js'],
  ['three consecutive matching readings', 'tests/gateway/debounce.test.js'],
  ['contradictory reading reset', 'tests/gateway/contradictory_reading.test.js'],
  ['virtual sensor heartbeat failure', 'tests/gateway/heartbeat.test.js'],
  ['stuck sensor detection', 'tests/gateway/stuck_sensor.test.js'],
  ['gate authorization', 'tests/gateway/gate_authorization.test.js'],
  ['invalid ticket rejection', 'tests/gateway/invalid_ticket.test.js'],
  ['duplicate event prevention', 'tests/gateway/duplicate_event.test.js'],
  ['event queue persistence', 'tests/simulation/event_queue.test.js'],
  ['offline replay', 'tests/simulation/offline_replay.test.js'],
  ['simulated payment', 'tests/integration/payment.test.js'],
  ['duplicate payment prevention', 'tests/integration/duplicate_payment.test.js'],
  ['role-based access', 'tests/integration/role_access.test.js'],
  ['historical-average prediction', 'tests/unit/prediction.test.js'],
  ['complete parking lifecycle', 'tests/integration/lifecycle.test.js'],
];

for (const [title, path] of skipped) {
  add(
    path,
    `describe('${title}', () => {
  test.skip('TODO(phase-2): ${title}', () => {
    throw new Error('This behaviour is not implemented in Phase 1.');
  });
});
`,
  );
}

add(
  'tests/helpers/envelope.js',
  `export function sampleEnvelope(overrides = {}) {
  return {
    eventId: 'evt-demo-1',
    eventType: 'sensor.reading',
    source: 'flutter-simulator',
    facilityId: 'demo-facility',
    deviceId: 'sensor-a-01',
    timestamp: '2026-01-01T00:00:00.000Z',
    sequence: 1,
    schemaVersion: 1,
    payload: { occupied: true },
    ...overrides,
  };
}
`,
);

add(
  'tests/fixtures/demo_ids.js',
  `export const demoIds = {
  facilityId: 'demo-facility',
  slotId: 'demo-slot',
  vehicleId: 'demo-vehicle',
  bookingId: 'demo-booking',
  sessionId: 'demo-session',
  receiptId: 'demo-receipt',
  sensorId: 'demo-sensor',
  alertId: 'demo-alert',
};
`,
);

let count = 0;
for (const [relative, contents] of files) {
  const target = join(backend, relative);
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, contents, 'utf8');
  count += 1;
}

console.log('Wrote ' + count + ' backend files.');
