import { TicketRepository } from './ticket.repository.js';

export class TicketService {
  constructor(repository = new TicketRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('TicketService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
