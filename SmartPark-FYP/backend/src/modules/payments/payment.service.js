import { PaymentRepository } from './payment.repository.js';

export class PaymentService {
  constructor(repository = new PaymentRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('PaymentService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
