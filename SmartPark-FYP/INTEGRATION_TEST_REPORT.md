# Integration test report

Date: 2026-12-03. Project `azuztpwamqcefczggxpf`.

`flutter analyze` on the engine, yard stage, staff operations, gateway, and live sync reported no issues.

`flutter test test/unit/simulation/simulation_engine_test.dart` passed, including the case where a vehicle stays at the gate until `acceptFromServer` and does not enter on a local token flag.

## Server checks

These ran in the database as the operator profile, then the fixture was removed.

| Check | Result |
| --- | --- |
| `staff_prepare_gate_fixture` | Created `FIX-01` through `FIX-10`. Eight valid, `FIX-09` expired, `FIX-10` reused. No plaintext token was returned |
| `staff_open_entry` on `FIX-01` | Authorized, created one arriving session |
| Second call for `FIX-01` | Returned the same session with `idempotent` true |
| `staff_open_entry` on `FIX-09` | Raised `TICKET_EXPIRED` |
| `staff_open_entry` on `FIX-10` | Raised `TICKET_ALREADY_USED` |
| Two overlapping bookings on A-30 | The second insert was rejected by the exclusion constraint. Both probe rows were deleted |
| `staff_note_entry_denial` | Wrote audit action `entry_denied` |
| `staff_clear_gate_fixture` | Left 0 `FIX-` bookings and 0 `FIX-` vehicles. 13 other bookings remained |

## Not recorded

A signed-in browser run of the ten-vehicle animation was not completed. A driver booking from the phone was not repeated in this phase. The phone path is still `create_booking`, `present_own_ticket`, pay, and `depart_after_payment`.
