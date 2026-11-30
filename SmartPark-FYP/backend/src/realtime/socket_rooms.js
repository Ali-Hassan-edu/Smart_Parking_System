export function facilityRoom(facilityId) {
  return 'facility:' + facilityId;
}

export const roomPolicy = {
  authenticated: false,
  note: 'Future rooms are facility-specific and require an authenticated socket. Phase 1 joins no rooms.',
};
