import { NotificationRepository } from './notification.repository.js';

export class NotificationService {
  constructor(repository = new NotificationRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('NotificationService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
