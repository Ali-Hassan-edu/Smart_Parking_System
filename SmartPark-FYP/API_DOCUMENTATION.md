# API

The Flutter app calls Supabase Remote Procedure Calls. The browser and the phone use the same project. The Node service under `backend/` is not the running authority.

A function rejects the call when `auth.uid()` is missing, the profile is not active, or the caller cannot operate the facility. The client does not decide that a token is valid.

## Driver

| Call | Purpose |
| --- | --- |
| `create_booking` | Reserve a free bay for a half-open interval and store a ticket hash |
| `reissue_ticket` | Replace an unused ticket hash. The new plaintext is returned once |
| `present_own_ticket` | The signed-in driver presents the plaintext token |
| `park_own_vehicle` | Record that the driver's own session is parked |
| `quote_checkout`, `pay_parking_session` | Price and pay from the demo wallet |
| `depart_after_payment` | Leave after payment, free the bay, and complete the booking |

## Operator and administrator

| Call | Purpose |
| --- | --- |
| `staff_open_entry` | Admit a confirmed booking. A second call for the same open session returns the same session. An expired hold raises `TICKET_EXPIRED`. A consumed ticket raises `TICKET_ALREADY_USED` |
| `staff_note_entry_denial` | Write the rejection to `gate_events` and `audit_logs`. A `FIX-` booking is cancelled so its bay can be used again |
| `staff_manual_entry` | Admit a plate, create the walk-in booking, and open an arriving session |
| `staff_prepare_gate_fixture` | Create five or ten `FIX-` bookings on the yard account. Pass `p_count` 5 or 10. No plaintext token is returned |
| `staff_clear_gate_fixture` | Delete only those `FIX-` rows |
| `process_sensor_event` | Three matching readings confirm empty or occupied |
| `confirm_vehicle_parked` | Mark the session parked after the occupied readings |
| `authorize_exit`, `complete_parking_session` | Operator exit path |
| `staff_collect_demo_fee` | Charge the yard account for an unknown plate |
| `admin_set_profile`, `admin_assign_operator` | Role and facility access |
| `staff_operational_report` | Counts for the facility |

Errors come back as codes such as `BOOKING_CONFLICT`, `SLOT_UNAVAILABLE`, `FORBIDDEN`, and `TICKET_ALREADY_USED`. The app maps those codes to short sentences. Tokens are not written to the audit log.
