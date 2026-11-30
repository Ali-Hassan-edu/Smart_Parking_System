import { SettingRepository } from './setting.repository.js';

export class SettingService {
  constructor(repository = new SettingRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('SettingService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
