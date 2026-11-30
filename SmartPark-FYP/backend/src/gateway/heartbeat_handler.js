export function recordHeartbeat() {
  throw Object.assign(new Error('Heartbeat handling is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
