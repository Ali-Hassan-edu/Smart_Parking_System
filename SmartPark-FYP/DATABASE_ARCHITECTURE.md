# Database architecture

Supabase project `azuztpwamqcefczggxpf` is the authority. The schema is already applied. Phase 4 did not add a second set of tables.

| Requested entity | Existing structure |
| --- | --- |
| Users | `auth.users` and `public.profiles` |
| Roles | `profiles.role`: driver, operator, administrator. Role changes are not taken from editable user metadata |
| User permissions | `user_facility_access` plus `app_private.can_operate` and `app_private.is_admin` inside the functions |
| Drivers | A profile with role driver. Public signup creates only that role |
| Vehicles | `vehicles` |
| Parking locations | `facilities` |
| Parking areas | `parking_floors` and `parking_zones` |
| Parking slots | `parking_slots`. Reservation comes from bookings. Physical occupancy is a separate column |
| Bookings and reservations | `bookings`. One row is both the reservation and the booking. Overlap is blocked by an exclusion constraint |
| QR authorization tokens | `parking_tickets.token_hash`. The plaintext token is not stored |
| Vehicle entry and exit records | `gate_events` and `parking_sessions` |
| Parking sensors | `virtual_sensors`, `sensor_events`, `sensor_health_events` |
| Simulation events | `simulation_runs` and `simulation_events` |
| Operator actions and audit | `audit_logs` |
| Notifications | `notifications` |

The migration `20261203160000_gate_authorization.sql` replaces `staff_open_entry` so a ticket can be consumed once, and adds the operator functions that prepare and clear the `FIX-` gate test. Those rows belong to the yard account. Clearing them does not delete any other booking.
