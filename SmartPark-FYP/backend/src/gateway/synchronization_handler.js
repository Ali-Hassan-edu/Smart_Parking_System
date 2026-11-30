export function replayEvents() {
  throw Object.assign(new Error('Offline replay is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
