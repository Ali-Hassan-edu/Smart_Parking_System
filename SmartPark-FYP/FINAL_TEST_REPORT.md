# Final test report

Date: 2026-12-03. A row is Pass only when that check was executed. Inspection of source code is not a pass.

| ID | Description | Expected | Actual | Status | Files | Remaining |
| --- | --- | --- | --- | --- | --- | --- |
| QA-01 | Count SmartPark Central bays | 40 | 40, and 0 physically occupied after the capacity test restored the previous values | Pass | `parking_slots` | None for the count |
| QA-02 | Generate 5 gate-test vehicles | 4 current and 1 expired, yard account only | `staff_prepare_gate_fixture(5)` returned 4 valid and 1 expired | Pass | `20261203170000_demo_gate_counts.sql` | Browser animation not recorded |
| QA-03 | Generate 10 | 6 valid cars, 2 valid motorcycles, 1 expired, 1 reused | The function returned those four groups | Pass | same migration | The ten were not watched driving in Chrome |
| QA-04 | One vehicle parks, pays, leaves, and frees the bay | Booking completed, sensor empty, slot empty | `FIX-01` ended `completed` / `empty` / `empty` after entry, three occupied readings, confirm, yard fee, exit authorization, three empty readings, and complete | Pass | lifecycle functions, `process_sensor_event` | The exit animation was not played in the browser |
| QA-05 | A driver cannot call operator entry | `FORBIDDEN` | A driver profile received `FORBIDDEN` from `staff_open_entry` | Pass | `staff_open_entry` | Phone UI was not opened |
| QA-06 | A cancelled `FIX-` booking cannot enter | `TICKET_EXPIRED` | `FIX-02` was set cancelled and `staff_open_entry` raised `TICKET_EXPIRED` | Pass | `staff_open_entry` | Not repeated from the driver app |
| QA-07 | A full yard refuses the gate test | `FIXTURE_CAPACITY`, then occupancy restored | The call was rejected with `FIXTURE_CAPACITY`. After restore, occupied bays were 0 and the slot count was 40 | Pass | `staff_prepare_gate_fixture(integer)` | A driver booking against a full yard was not tapped in the app |
| QA-08 | Reset removes only `FIX-` rows | Fixture gone, other bookings kept | 0 `FIX-` bookings and 0 `FIX-` vehicles remained. Other bookings were still 13 | Pass | `staff_clear_gate_fixture` | None |
| QA-09 | The yard engine does not enter before the server accepts | Vehicle stays verifying, then parks only after `acceptFromServer` | `simulation_engine_test.dart` passed, including that case, the local 8-plus-2 rehearsal, pause, and one exit | Pass | `simulation_engine_test.dart` | This test does not call Supabase |
| QA-10 | A driver on the phone cannot open the administrator shell | Redirect away from the admin dashboard | The route guard returns `/staff/use-web` when the test runs off the web. The test passed | Pass | `auth_guard.dart`, `auth_flow_test.dart` | The web case, where a driver is sent home, was not executed because `kIsWeb` is false in the test |
| QA-11 | Overlapping bookings on one bay | Second insert rejected | Executed earlier on 2026-12-03 and recorded in `INTEGRATION_TEST_REPORT.md`. Not repeated in this pass | Pass, prior run | booking exclusion constraint | Not repeated |
| QA-12 | Expired and reused tickets | `TICKET_EXPIRED` and `TICKET_ALREADY_USED` | Executed earlier on 2026-12-03 against the fixture. Not repeated as separate calls in this pass. QA-06 repeated the cancelled/expired rejection | Pass, prior run | `INTEGRATION_TEST_REPORT.md` | Not repeated for a reused ticket in this pass |
| QA-13 | Flutter registration, login, forgot password, profile, vehicles, booking, QR, history, cancel, notifications, logout | Each screen works against Supabase | Not executed on a device or in the browser in this pass | Not run | driver feature screens | Needs a signed-in phone or browser pass |
| QA-14 | Admin statistics, slots, drivers, bookings, operators, sensors, reports, audit, settings | Each screen reads or writes the server | Not clicked in this pass. Many named admin routes are still `PlaceholderScreen` | Not run | admin screens | See `KNOWN_ISSUES.md` |
| QA-15 | Operator yard animation of ten vehicles, including both manual registrations | Eight enter, two wait, both are registered, ten park | The server can create and judge the ten. The Chrome animation and the two manual registrations were not performed | Not run | `simulation_stage.dart` | Sign in and press Authorization test |
| QA-16 | Two clients see the same booking without a measured delay | Both update from Realtime | The channel is subscribed. No two-browser timing was recorded | Not run | `supabase_live_sync.dart` | Needs two signed-in clients |

`flutter analyze` on the yard stage, engine, and staff operations reported no issues after the demonstration controls were added.
