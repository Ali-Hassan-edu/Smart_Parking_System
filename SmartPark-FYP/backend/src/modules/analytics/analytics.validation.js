import { body } from 'express-validator';

export const analyticsRules = [
  body().custom(() => {
    throw new Error('AnalyticsSummary validation is not mounted in Phase 1.');
  }),
];
