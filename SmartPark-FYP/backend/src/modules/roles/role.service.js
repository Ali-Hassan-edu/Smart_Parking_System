import { RoleRepository } from './role.repository.js';

export class RoleService {
  constructor(repository = new RoleRepository()) {
    this.repository = repository;
  }

  async execute() {
    throw Object.assign(new Error('RoleService is not implemented in Phase 1.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
