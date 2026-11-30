import { body } from 'express-validator';

export const notificationRules = [
  body().custom(() => {
    throw new Error('Notification validation is not mounted in Phase 1.');
  }),
];
