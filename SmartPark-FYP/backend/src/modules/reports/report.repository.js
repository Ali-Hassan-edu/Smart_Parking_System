import { Report } from './report.model.js';

export class ReportRepository {
  async execute() {
    if (Report.modelName !== 'Report') {
      throw new Error('Unexpected Report model.');
    }
    throw Object.assign(new Error('ReportRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
