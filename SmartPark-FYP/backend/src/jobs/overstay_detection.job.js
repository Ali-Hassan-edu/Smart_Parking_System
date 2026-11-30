export const overstayDetectionJob = {
  name: 'overstay_detection',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('overstay_detection is disabled in Phase 1 and must not mutate records.');
  },
};
