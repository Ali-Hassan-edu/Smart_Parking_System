# Simulation rules

The occupancy and booking rules below are implemented in the API. Gate movement, offline replay, and billing are not. The foundation test received `slot.updated` in the facility room within two seconds.

## Occupancy

- A bay is physically empty or occupied.
- Reservation status is stored separately.
- Sensor health is stored separately.
- A sensor failure does not mark an occupied bay available.
- Three consecutive matching readings confirm a new occupancy state.
- A contradictory reading resets that sequence.
- The device gateway accepts confirmed changes. The app should then reflect them within about two seconds in a normal demo.

## Bookings

- No overlapping reservation for the same slot.
- Fifteen-minute arrival hold.
- No-show reservations expire.
- A cancelled booking does not become active without a new or restored reservation.
- A completed booking cannot be cancelled.

## Gates

- Opening requires backend authorization.
- QR or manual codes are validated.
- A ticket cannot be reused.
- Entry and exit are idempotent.
- Only operators and administrators can use simulation controls.
- Authorization and the gate animation are separate.

## Offline

- Queue events with unique ids, timestamps, and sequence numbers.
- Replay them when the connection returns.
- Ignore duplicates.
- Do not create bookings or payments while disconnected.
- Keep local simulation state apart from confirmed state.

## Billing

- Charge from authoritative entry and exit timestamps.
- Hourly rate and a configurable peak multiplier.
- Simulated wallet only.
- One receipt, and no second charge for the same session.

## Prediction

- Average historical occupancy by weekday and hour.
- No machine-learning model.
- Predicted availability is not confirmed availability.
