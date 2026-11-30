import 'dotenv/config';
import http from 'node:http';
import { createApp } from './app.js';
import { loadConfig } from './config/env.js';
import { connectDatabase } from './config/database.js';
import { attachSocketServer } from './realtime/socket_server.js';
import { startJobs } from './jobs/job_registry.js';

const config = loadConfig();
const app = createApp({ corsOrigins: config.corsOrigins });
const server = http.createServer(app);
const jobs = startJobs({ schedule: true });
const database = await connectDatabase(config.mongoUri);

attachSocketServer(server, { corsOrigins: config.corsOrigins });

server.listen(config.port, () => {
  console.log('SmartPark API listening on port ' + config.port);
  console.log(database.connected ? 'MongoDB connected.' : 'MongoDB not connected: ' + database.reason);
  console.log('Background jobs skipped: ' + jobs.skipped.join(', '));
});
