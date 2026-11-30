export const occupancySnapshotJob = {
  name: 'occupancy_snapshot',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('occupancy_snapshot is disabled in Phase 1 and must not mutate records.');
  },
};
