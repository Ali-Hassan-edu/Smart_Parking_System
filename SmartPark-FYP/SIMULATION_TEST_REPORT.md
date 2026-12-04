# Simulation test report

Date: 2026-12-03.

Command, from `apps/smartpark`:

`flutter test test/unit/simulation/simulation_engine_test.dart`

Result: 6 tests passed.

`flutter analyze` on the engine, painter, stage, yard workspace, and operator dashboard reported no issues.

## Cases

| Case | Result |
| --- | --- |
| One car | Passed. It parked in an A bay. |
| One motorcycle | Passed. It parked in a B bay. |
| Five vehicles | Passed. Four parked and one stayed outside with "Booking token already used". |
| Ten vehicles, eight booked and two rejected | Passed. The two reasons were "Booking token already used" and "Booking window has expired". |
| Manual registration of both rejected vehicles | Passed. The second attempt to take the same bay was refused. All ten then parked in ten different bays, with ten occupied sensor marks. |
| Full yard | Passed. The arrival stayed outside with "No suitable bay is free" and nothing parked. |
| Duplicate bay | Passed. Covered by the second registration in the ten-vehicle test. |
| Exit | Passed. The sensor returned to empty and the bay was released. |
| Sensor error | Passed. A bay marked out of service started as a sensor error and was not assigned. |
| Pause and resume | Passed. Twenty ticks while paused left the position and path progress unchanged. The next tick advanced the path by `0.05 / 4.2`. |
| Reset demo | Passed. The vehicle list was empty and the log said customer bookings were not changed. |
| Queue spacing | Passed. Two queued vehicles were 22 pixels apart. |
| One vehicle on the path | Passed. During the first half of the ten-vehicle run the engine never had more than one vehicle in entering, moving, parking, or exiting. |

## Not recorded

A signed-in operator session in Chrome was not walked through for this report. The unit test drives the engine directly. It does not open the gate records or insert bookings.

The demonstration does not send a QR token to Supabase. Real token checks remain `present_own_ticket` and `staff_open_entry`. A real unknown plate remains **Manual entry**, which calls `staff_manual_entry`.
