# Acceptance criteria

A later phase is acceptable when:

- Overlapping bookings are rejected by an atomic server write.
- A no-show expires after 15 minutes.
- Occupancy flips only after three matching readings and resets on a contradiction.
- A dead sensor does not free an occupied bay.
- An invalid or reused ticket does not open a gate.
- The same event id and the same payment are applied once.
- Offline events replay in order.
- Prediction is an average and is labeled as a prediction.
- Release builds hide the screen gallery and still deny unauthenticated API calls.

None of these criteria pass in Phase 1.
