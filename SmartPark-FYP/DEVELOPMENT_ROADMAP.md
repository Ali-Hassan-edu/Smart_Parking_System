# Development roadmap

## Phase 1 — done

Project structure, placeholder UI, fail-closed API, contracts, and documentation.

## Phase 2 — in progress

Implemented and covered by `tests/integration/foundations.test.js`:

1. Driver registration, login, hashed passwords, JWT expiry, blocked accounts, and role checks. Public registration cannot create an administrator or operator.
2. Facility and slot reads for signed-in users, and administrator writes.
3. Idempotent SmartPark Central seed: four car bays, two motorcycle bays, six sensors, one entry gate, and one exit gate.
4. Driver vehicle records.
5. Bookings with an atomic slot-interval update, a 15-minute arrival hold, cancellation, and a no-show job.
6. Opaque ticket tokens and QR rendering.
7. Device gateway debounce, duplicate rejection, and sensor-failure protection.
8. Authenticated Socket.io facility rooms.
9. A basic simulator canvas that proposes sensor events and waits for the API.

Still later:

- Gate authorization separate from the Flutter animation.
- Simulated wallet payment, one charge per session, and a receipt.
- Offline queue and replay.
- Weekday and hour averages for prediction, labeled as predictions.
- Google Stitch screens, using the existing widgets and routes.

`tests/integration/foundations.test.js` passed: 13 tests. MongoDB is standalone. A replica set is not required.

## Later

Reports, audit log, and sensor diagnostics. No hardware firmware and no external AI service.
