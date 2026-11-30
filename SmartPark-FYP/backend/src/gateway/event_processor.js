export function processDeviceEvent() {
  throw Object.assign(new Error('Event processing is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
