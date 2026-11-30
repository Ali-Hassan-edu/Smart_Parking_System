import { ReportRepository } from './report.repository.js';

export class ReportService {
  constructor(repository = new ReportRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('ReportService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
