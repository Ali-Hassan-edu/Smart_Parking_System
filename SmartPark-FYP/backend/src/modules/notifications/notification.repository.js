import { Notification } from './notification.model.js';

export class NotificationRepository {
  async execute() {
    if (Notification.modelName !== 'Notification') {
      throw new Error('Unexpected Notification model.');
    }
    throw Object.assign(new Error('NotificationRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
