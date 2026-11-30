export const predictionGenerationJob = {
  name: 'prediction_generation',
  enabled: false,
  schedule: '0 * * * *',
  run() {
    throw new Error('prediction_generation is disabled in Phase 1 and must not mutate records.');
  },
};
