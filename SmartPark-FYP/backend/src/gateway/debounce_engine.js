export function considerReading() {
  throw Object.assign(new Error('Occupancy debounce is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
