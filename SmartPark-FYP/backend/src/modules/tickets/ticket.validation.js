import { body } from 'express-validator';

export const ticketRules = [
  body().custom(() => {
    throw new Error('Ticket validation is not mounted in Phase 1.');
  }),
];
