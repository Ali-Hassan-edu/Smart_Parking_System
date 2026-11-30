export function routeEvent() {
  throw Object.assign(new Error('Event routing is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
