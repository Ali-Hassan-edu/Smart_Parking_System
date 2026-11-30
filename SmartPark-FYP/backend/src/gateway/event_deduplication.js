export function rememberEvent() {
  throw Object.assign(new Error('Duplicate detection is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
