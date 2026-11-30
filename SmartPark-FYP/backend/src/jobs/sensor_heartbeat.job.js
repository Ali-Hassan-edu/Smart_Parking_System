export const sensorHeartbeatJob = {
  name: 'sensor_heartbeat',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('sensor_heartbeat is disabled in Phase 1 and must not mutate records.');
  },
};
