import { AuditLogRepository } from './audit.repository.js';

export class AuditLogService {
  constructor(repository = new AuditLogRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('AuditLogService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
