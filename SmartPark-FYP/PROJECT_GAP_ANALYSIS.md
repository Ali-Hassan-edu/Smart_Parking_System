# Project gap analysis

Audit date: 2026-12-03. Compared with the FYP specification for a driver phone, an admin browser dashboard, an operator browser dashboard, and a yard that moves vehicles only after the server authorizes them.

The screen inventory is `SCREEN_DESIGN_SPECIFICATION.md`. The yard coordinates and the ten-vehicle case are `PARKING_SIMULATION_SPECIFICATION.md`. This file is the classification.

No architectural or visual rebuild is included in this audit.

## How the project is actually built

| Piece | Finding |
| --- | --- |
| Flutter driver app | `apps/smartpark`, driver routes and `driver_shell.dart`. Phone only |
| Admin web | Same Flutter project in Chrome, `admin_shell.dart`, `admin_sidebar.dart` |
| Operator web | Same Flutter project in Chrome, `operator_shell.dart`, `operator_sidebar.dart` |
| Separate web framework | None. Do not add one |
| Backend that runs | Supabase project `azuztpwamqcefczggxpf`. Roles live on `public.profiles` |
| Backend that is stored but not the runtime | `backend/` Node.js |
| Yard | `twin_painter.dart` and `yard_design.dart`. 30 car bays and 10 motorcycle bays are in the database, with 40 sensors |

## Classification

| Feature | Class | Evidence |
| --- | --- | --- |
| Driver registration and login | COMPLETE | Signup creates a driver. Staff cannot be created there |
| Driver profile | COMPLETE | `profile_screen.dart` |
| Vehicles, car and motorcycle | COMPLETE | `my_vehicles_screen.dart`. Extra types are not an admin catalog |
| One facility, live free / reserved / occupied / capacity | COMPLETE | Driver home reads SmartPark Central |
| Choose a bay and book it | COMPLETE | Home grid calls create booking |
| System assigns a bay without a tap | PARTIALLY IMPLEMENTED | Server allocation exists. The home screen uses the tapped bay |
| Date and time as a clear step | PARTIALLY IMPLEMENTED | Home uses a two-minute start and a one-hour stay. `create_booking_screen.dart` is a second path |
| Confirm screen that shows live counts before save | NOT IMPLEMENTED | The tap books immediately |
| Booking id and QR | COMPLETE | QR on the phone. Database stores `token_hash` |
| My bookings, cancel before entry | COMPLETE | `my_bookings_screen.dart`, cancel on the home screen |
| Separate upcoming, active, completed, cancelled pages | NOT IMPLEMENTED | `upcoming_bookings_screen.dart` and `past_bookings_screen.dart` are placeholders. One list covers the rows |
| Notifications inside the app | PARTIALLY IMPLEMENTED | Rows are written and listed. No outside delivery |
| Entry and exit history | PARTIALLY IMPLEMENTED | `parking_history_screen.dart` reads completed visits. Details screen is a placeholder |
| Pay and leave | COMPLETE | Demo wallet, `pay_parking_session`, `depart_after_payment` |
| Phone is driver-only | COMPLETE | `auth_guard.dart`, `staff_web_screen.dart` |
| Admin and operator are different roles | COMPLETE | `profiles.role`, separate shells |
| Admin live counts | PARTIALLY IMPLEMENTED | Dashboard counts slots. It is not the full statistics set |
| Manage a second facility, operators, and vehicle categories | NOT IMPLEMENTED | Related screens are placeholders or read-only lists |
| Operator authorize a booked vehicle | COMPLETE | `staff_open_entry` on the operator dashboard |
| Operator manual plate and bay | COMPLETE | `staff_manual_entry` |
| Operator verify a token on the server | COMPLETE | `present_own_ticket` and the verify screen call the server |
| Yard of 40 aligned bays, cars and bikes, sensor dots | COMPLETE | Migration `20261203150000_forty_slot_yard.sql`, `twin_painter.dart` |
| One authorized vehicle drives to its bay and one leaves | PARTIALLY IMPLEMENTED | Path works for the selected visit. It is not a queue |
| Reserved bay draws no car | COMPLETE | Live map ignores bookings that have no session |
| Gate stays closed until the server accepts the token | PARTIALLY IMPLEMENTED | The server rejects a bad token. The yard does not show that vehicle waiting outside a closed gate |
| Queue of ten, eight admitted, two held, then manual admit | PARTIALLY IMPLEMENTED | The demonstration engine does this in memory on the operator Live map. It does not insert the ten bookings. The unit test passed. A signed-in browser recording has not been made |
| Pause, resume, speed, reset demonstration | PARTIALLY IMPLEMENTED | Admin digital twin pauses one scripted vehicle. It can still touch real server calls. It is not a separate demonstration mode |
| Sensor empty versus occupied, three readings | COMPLETE | `process_sensor_event`, `confirm_vehicle_parked` |
| Sensor states named exactly as the specification | NEEDS REPAIR | The database uses empty, occupied, and a health status. It does not store VEHICLE_DETECTED or RESERVED on the sensor. Reserved is a booking. The painter dot does not show a distinct error state |
| No double booking | COMPLETE | Exclusion constraint and booking functions |
| No-show expiry | COMPLETE | Scheduled function |
| Realtime refresh | PARTIALLY IMPLEMENTED | Supabase realtime bumps the signed-in client. A measured delay between phone and browser has not been recorded |
| Placeholder pages presented as product screens | NEEDS REPAIR | They correctly say they are outside the current flow. They must not be counted as features |

## Files to change when implementation is allowed

Do not change these until the review accepts the plan.

| Goal | Files |
| --- | --- |
| Queue apron and hold box | `yard_design.dart`, `twin_painter.dart`, `20261203150000_forty_slot_yard.sql` only by a new migration that shifts x, not by editing the applied file |
| Drive vehicles one at a time from the queue | `operator_dashboard_screen.dart`, `live_fleet_map.dart`, `driver_visit_map.dart` |
| Show a rejected token outside the gate | `operator_dashboard_screen.dart`, `supabase_gateway.dart` for the message already returned by the server |
| Manual admit from the hold box | `operator_walk_in_registration_screen.dart`, existing `staff_manual_entry` |
| Driver confirm before save | `driver_home_screen.dart` |
| One booking path for date and time | `driver_home_screen.dart`, `create_booking_screen.dart` |
| Demonstration that cannot corrupt live rows | `simulation_dashboard_screen.dart` |

Leave `backend/` in place. Do not add a second web app. Do not delete placeholder files.

## Implementation order, after review

1. Record a signed-in browser run of the ten-vehicle demonstration on the operator Live map.
2. Keep real arrivals on `staff_open_entry` and `staff_manual_entry`. The demonstration must stay labeled and must not write those rows.
3. Add the driver confirm step with live counts.
4. Only then fill a placeholder if the specification still needs that page.

## Not done, and not to be marked done

The engine unit test recorded one car, one bike, five vehicles, ten vehicles, the two rejection reasons, manual assignment of both held vehicles, a full yard, duplicate bay assignment, exit and sensor release, pause, and reset. A signed-in browser run, two drivers racing for one real bay, and admin versus operator restrictions have not been recorded.
