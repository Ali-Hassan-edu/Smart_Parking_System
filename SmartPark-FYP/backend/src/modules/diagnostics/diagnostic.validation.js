import { body } from 'express-validator';

export const diagnosticRules = [
  body().custom(() => {
    throw new Error('SensorDiagnostic validation is not mounted in Phase 1.');
  }),
];
