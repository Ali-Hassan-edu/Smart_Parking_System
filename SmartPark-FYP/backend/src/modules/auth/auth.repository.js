import { AuthAccount } from './auth.model.js';

export class AuthAccountRepository {
  async execute() {
    if (AuthAccount.modelName !== 'AuthAccount') {
      throw new Error('Unexpected AuthAccount model.');
    }
    throw Object.assign(new Error('AuthAccountRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
