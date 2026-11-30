import { Ticket } from './ticket.model.js';

export class TicketRepository {
  async execute() {
    if (Ticket.modelName !== 'Ticket') {
      throw new Error('Unexpected Ticket model.');
    }
    throw Object.assign(new Error('TicketRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
