export async function hashPassword(plain) {
  if (typeof plain !== 'string' || plain.length === 0) {
    throw new Error('Password is required.');
  }
  throw new Error('Password hashing is not implemented in Phase 1. bcryptjs is installed for a later phase and no hash is stored.');
}
