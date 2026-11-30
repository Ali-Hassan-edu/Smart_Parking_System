# System architecture

Proposed shape:

1. The Flutter app renders driver, admin, operator, and simulator screens.
2. The simulator emits virtual events. It does not confirm occupancy.
3. The Node device gateway will validate, deduplicate, and debounce those events.
4. Express modules will own bookings, sessions, gates, billing, and payments.
5. Socket.io will later publish facility-scoped events to authenticated clients.

Phase 1 wires the processes and the contracts. The gateway returns 501 for a valid event. Jobs do not run.

## Supervisor approval

MongoDB and the Flutter Web admin portal are proposals, not approved submission decisions.
