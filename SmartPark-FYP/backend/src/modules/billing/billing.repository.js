import { FeeBreakdown } from './billing.model.js';

export class FeeBreakdownRepository {
  async execute() {
    if (FeeBreakdown.modelName !== 'FeeBreakdown') {
      throw new Error('Unexpected FeeBreakdown model.');
    }
    throw Object.assign(new Error('FeeBreakdownRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
