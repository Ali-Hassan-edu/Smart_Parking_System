import { Receipt } from './receipt.model.js';

export class ReceiptRepository {
  async execute() {
    if (Receipt.modelName !== 'Receipt') {
      throw new Error('Unexpected Receipt model.');
    }
    throw Object.assign(new Error('ReceiptRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
