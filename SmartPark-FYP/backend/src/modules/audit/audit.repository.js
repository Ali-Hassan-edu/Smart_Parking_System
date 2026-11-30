import { AuditLog } from './audit.model.js';

export class AuditLogRepository {
  async execute() {
    if (AuditLog.modelName !== 'AuditLog') {
      throw new Error('Unexpected AuditLog model.');
    }
    throw Object.assign(new Error('AuditLogRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
