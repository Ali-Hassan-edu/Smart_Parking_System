import cron from 'node-cron';
import { bookingExpiryJob } from './booking_expiry.job.js';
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

export function startJobs(options = {}) {
  const started = [];
  const skipped = [];
  for (const job of jobs) {
    if (!job.enabled || options.schedule !== true) {
      skipped.push(job.name);
      continue;
    }
    cron.schedule(job.schedule, () => {
      Promise.resolve(job.run()).catch((error) => {
        console.error(job.name + ' failed: ' + error.message);
      });
    });
    started.push(job.name);
  }
  return { started, skipped };
}
