import { AnalyticsSummaryRepository } from './analytics.repository.js';

export class AnalyticsSummaryService {
  constructor(repository = new AnalyticsSummaryRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('AnalyticsSummaryService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
