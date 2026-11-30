import { AnalyticsSummary } from './analytics.model.js';

export class AnalyticsSummaryRepository {
  async execute() {
    if (AnalyticsSummary.modelName !== 'AnalyticsSummary') {
      throw new Error('Unexpected AnalyticsSummary model.');
    }
    throw Object.assign(new Error('AnalyticsSummaryRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
