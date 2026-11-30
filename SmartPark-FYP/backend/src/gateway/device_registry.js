export function registerDevice() {
  throw Object.assign(new Error('Device registration is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
