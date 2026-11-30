import { body } from 'express-validator';

export const sensorRules = [
  body().custom(() => {
    throw new Error('Sensor validation is not mounted in Phase 1.');
  }),
];
