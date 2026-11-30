export function applyOccupancy() {
  throw Object.assign(new Error('Occupancy changes is not implemented in Phase 1. Confirmed parking state is unchanged.'), {
    statusCode: 501,
    code: 'NOT_IMPLEMENTED',
  });
}
