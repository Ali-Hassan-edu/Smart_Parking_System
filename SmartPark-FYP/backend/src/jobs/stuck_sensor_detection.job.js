export const stuckSensorDetectionJob = {
  name: 'stuck_sensor_detection',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('stuck_sensor_detection is disabled in Phase 1 and must not mutate records.');
  },
};
