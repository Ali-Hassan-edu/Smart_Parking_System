import { ReceiptRepository } from './receipt.repository.js';

export class ReceiptService {
  constructor(repository = new ReceiptRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('ReceiptService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
