# Authorization flow

The database stores `parking_tickets.token_hash`. The phone keeps the plaintext token in secure storage under `smartpark.ticket.{bookingId}`. The QR code contains that opaque token, not a booking id and not a slot id.

## Driver at the gate

1. The driver books with `create_booking`. The server checks the interval, locks the bay against overlaps, and writes the hash.
2. The driver taps I'm here. The phone sends the plaintext to `present_own_ticket`.
3. The server hashes it and checks the booking, the driver, the vehicle, the window, the status, and that `entry_used_at` is empty.
4. On success it marks the ticket used, checks the booking in, and inserts an arriving session and an entry gate event.
5. A second presentation of the same token fails.

## Operator at the gate

The operator cannot read the driver's plaintext token. `staff_open_entry` receives the booking id and applies the same status, window, and single-use checks. Success writes an audit row `entry_authorized`. Failure raises, and the yard then calls `staff_note_entry_denial`, which writes `entry_denied` and a gate event. The reason is the code, not the token.

`FIX-09` is outside the fifteen-minute hold, so the server raises `TICKET_EXPIRED`. `FIX-10` already has `entry_used_at` set, so the server raises `TICKET_ALREADY_USED`. Neither call opens a session.

## After authorization

The yard animation starts only after that server response. When the vehicle reaches the bay, the yard sends three occupied sensor readings and calls `confirm_vehicle_parked`. Physical occupancy changes there. The reservation and the sensor stay separate until that point.

A walk-in uses `staff_manual_entry`. The operator's button does not insert the booking itself.
