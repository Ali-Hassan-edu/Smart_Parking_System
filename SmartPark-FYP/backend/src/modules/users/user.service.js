import { UserRepository } from './user.repository.js';

export class UserService {
  constructor(repository = new UserRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('UserService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
