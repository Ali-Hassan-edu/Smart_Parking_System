# Functional requirements

These are targets. Phase 1 does not satisfy them.

- Register a driver and a vehicle.
- Show facilities and slot availability.
- Reserve a slot without overlapping another active reservation.
- Hold a reservation for 15 minutes after the scheduled arrival, then expire a no-show.
- Issue a single-use ticket code.
- Authorize virtual entry and exit on the server.
- Confirm occupancy only after three consecutive matching readings. A contradictory reading resets the sequence.
- Keep reservation status, physical occupancy, and sensor health separate. A failed sensor does not mark an occupied bay available.
- Bill from entry and exit timestamps, with an hourly rate and a peak multiplier, in integer minor units.
- Pay only from a simulated wallet, once per session, and issue a receipt.
- Queue simulator events while offline and replay them without duplicates. New bookings and payments stay unavailable offline.
- Predict occupancy from weekday and hour averages, and label it as a prediction.
