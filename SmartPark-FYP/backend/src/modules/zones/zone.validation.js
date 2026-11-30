import { body } from 'express-validator';

export const zoneRules = [
  body().custom(() => {
    throw new Error('Zone validation is not mounted in Phase 1.');
  }),
];
