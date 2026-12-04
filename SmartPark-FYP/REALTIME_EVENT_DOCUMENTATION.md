# Realtime events

There is one Supabase Realtime channel, `smartpark-confirmed-state`, in `supabase_live_sync.dart`. It listens to `parking_slots`, `bookings`, `parking_sessions`, `virtual_sensors`, `wallets`, `notifications`, `alerts`, and `gate_events`. A change bumps `liveRevisionProvider`. The signed-in screens reload from the database. They do not keep a second occupancy count.

The names in the phase brief map onto those rows:

| Name | What changes |
| --- | --- |
| booking.created, reservation.created | a `bookings` insert |
| booking.cancelled | `bookings.status` becomes cancelled |
| reservation.expired | the scheduled no-show job sets the booking expired |
| vehicle.arrived, authorization.approved, gate.opened, vehicle.entered | `staff_open_entry` or `present_own_ticket` inserts the session and an authorized `gate_events` row |
| authorization.rejected | `staff_note_entry_denial` inserts a gate event whose outcome is the reason |
| vehicle.parked, sensor.occupied | three occupied readings, then `confirm_vehicle_parked` |
| vehicle.exited, sensor.empty, slot.available | `depart_after_payment` or the operator complete path sets the sensor empty and frees the bay |

The yard queue uses the booking id as the vehicle id. A reload updates that same vehicle instead of adding another one. A booked bay draws no car until an arriving or parked session exists.

A measured delay between two browsers has not been recorded.
