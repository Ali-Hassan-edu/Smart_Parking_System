import 'dotenv/config';
import mongoose from 'mongoose';
import { connectDatabase } from '../config/database.js';
import { loadConfig } from '../config/env.js';
import { seedDatabase } from './seed.js';

const config = loadConfig();
const database = await connectDatabase(config.mongoUri);
if (!database.connected) {
  console.error('MongoDB is not connected: ' + database.reason);
  process.exit(1);
}
const result = await seedDatabase();
console.log('Seeded SmartPark Central at ' + result.facilityId + ' (' + database.topology + ').');
await mongoose.disconnect();
