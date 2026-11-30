import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import rateLimit from 'express-rate-limit';
import { apiRouter } from './routes.js';
import { notFound } from './middleware/not_found.js';
import { errorHandler } from './middleware/error_handler.js';
import { databaseStatus } from './config/database.js';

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
    const database = databaseStatus();
    res.status(200).json({
      success: true,
      data: {
        status: 'ok',
        service: 'smartpark-api',
        phase: 2,
        database: database.state,
        topology: database.topology,
        authentication: 'jwt',
      },
    });
  });
  app.use('/api', apiRouter);
  app.use(notFound);
  app.use(errorHandler);
  return app;
}

export const app = createApp();
