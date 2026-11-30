import { FeeBreakdownRepository } from './billing.repository.js';

export class FeeBreakdownService {
  constructor(repository = new FeeBreakdownRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('FeeBreakdownService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
