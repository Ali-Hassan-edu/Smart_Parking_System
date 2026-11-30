import { body } from 'express-validator';

export const auditRules = [
  body().custom(() => {
    throw new Error('AuditLog validation is not mounted in Phase 1.');
  }),
];
