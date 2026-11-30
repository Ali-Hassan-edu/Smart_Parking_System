import { Role } from './role.model.js';

export class RoleRepository {
  async execute() {
    if (Role.modelName !== 'Role') {
      throw new Error('Unexpected Role model.');
    }
    throw Object.assign(new Error('RoleRepository is not implemented in Phase 1. No documents are read or written.'), {
      statusCode: 501,
      code: 'NOT_IMPLEMENTED',
    });
  }
}
