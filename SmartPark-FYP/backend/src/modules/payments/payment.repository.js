import { Payment } from './payment.model.js';

export class PaymentRepository {
  async execute() {
    if (Payment.modelName !== 'Payment') {
      throw new Error('Unexpected Payment model.');
    }
    throw Object.assign(new Error('PaymentRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
