import { Setting } from './setting.model.js';

export class SettingRepository {
  async execute() {
    if (Setting.modelName !== 'Setting') {
      throw new Error('Unexpected Setting model.');
    }
    throw Object.assign(new Error('SettingRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
