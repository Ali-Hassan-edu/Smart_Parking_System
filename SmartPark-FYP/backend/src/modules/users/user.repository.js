import { User } from './user.model.js';

export class UserRepository {
  async execute() {
    if (User.modelName !== 'User') {
      throw new Error('Unexpected User model.');
    }
    throw Object.assign(new Error('UserRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
