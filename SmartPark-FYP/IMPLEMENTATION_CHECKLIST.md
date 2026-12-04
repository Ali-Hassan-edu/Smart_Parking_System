# Implementation checklist

Audit date: 2026-12-03. This file is the working list for the FYP specification. Status is what the code and the live Supabase project actually do. A row is not marked done because a screen exists.

The web dashboard is the same Flutter project (`apps/smartpark`) compiled for the browser. There is no second web framework. The phone build is the driver app. Staff routes on the phone open a notice that points staff to the browser. The Node service under `backend/` remains in the repository and is not the running authority. Supabase project `azuztpwamqcefczggxpf` is the authority for bookings, occupancy, payments, and gate authorization.

## Architecture

| Piece | Where | Status |
| --- | --- | --- |
| Driver mobile app | Flutter, `lib/features/*` driver routes, `lib/shared/layouts/driver_shell.dart` | Working for sign-in, vehicles, booking, QR, pay, leave |
| Admin and operator web | Same Flutter app on Chrome, `admin_shell.dart`, `operator_shell.dart` | Working shell. Many admin pages are still placeholders |
| Authority | Supabase PostgreSQL functions and RLS | Working for the current visit lifecycle |
| Legacy API | `backend/` Node.js | Present, not the runtime |
| Realtime | `lib/core/supabase/supabase_live_sync.dart` | Sessions, slots, bookings, wallets refresh the signed-in client |

## Driver mobile

| Requirement | Status | Files |
| --- | --- | --- |
| Registration and login | Done. Public signup creates a driver only | `login_screen.dart`, `register_screen.dart` |
| Profile | Done | `profile_screen.dart`, `edit_profile_screen.dart` |
| Multiple vehicles, car and motorcycle | Done. Extra configurable types are not an admin screen | `my_vehicles_screen.dart`, `add_vehicle_screen.dart` |
| Choose a facility and a free bay | Partial. One live facility, SmartPark Central. The driver picks a free bay on the home grid | `driver_home_screen.dart` |
| Date and time selection as its own step | Partial. Home booking uses now+2 minutes for one hour. A separate create-booking screen exists | `driver_home_screen.dart`, `create_booking_screen.dart` |
| Free, reserved, occupied, and capacity counts | Done on the driver home, from live slots | `driver_home_screen.dart` |
| System-assigned bay | Partial. `automatic_allocation` exists on the server. The home screen assigns the bay the driver taps | `20261202100000_automatic_allocation.sql` |
| Booking id and QR | Done. The database stores `token_hash`. The phone keeps the plaintext token | `qr_ticket_screen.dart` |
| Upcoming, active, completed, cancelled | Partial. My bookings shows the driver's rows. A separate past-bookings screen is still a placeholder | `my_bookings_screen.dart`, `past_bookings_screen.dart` |
| Cancel within rules | Partial. Cancel is available before check-in | `driver_home_screen.dart` |
| Notifications | Partial. Rows are written. The notifications screen reads them. Push to an outside inbox is not connected | `notifications_screen.dart` |
| Entry and exit history | Partial. Parking history reads completed visits | `parking_history_screen.dart` |
| Live statistics before confirm | Partial. The home grid shows counts before the tap. There is no separate confirm panel with those counts | `driver_home_screen.dart` |
| No yard animation on the phone | Done. The phone does not draw the moving vehicle | `driver_home_screen.dart` |

## Admin and operator web

| Requirement | Status | Files |
| --- | --- | --- |
| Separate admin and operator roles | Done. Role comes from `public.profiles`, not editable user metadata | `auth_guard.dart` |
| Staff kept off the phone app | Done | `staff_web_screen.dart`, `login_screen.dart` |
| Admin counts for slots, drivers, vehicles, bookings | Partial. The admin dashboard reads live slot counts. It is not the full statistics board in the spec | `admin_dashboard_screen.dart` |
| Operator dashboard and live yard | Partial. The Live map queues real confirmed bookings and drives a vehicle only after `staff_open_entry` or `staff_manual_entry`. The signed-in animation was not recorded | `operator_dashboard_screen.dart`, `simulation_stage.dart` |
| QR check and manual entry | Partial. Operator can open entry for a booking and register an unknown plate | `operator_verify_ticket_screen.dart`, `operator_walk_in_registration_screen.dart` |
| Reject an unauthorized vehicle with a closed gate | Done inside the demonstration. The two vehicles without a token stop outside and show the reason. A real token is still decided by the server | `simulation_engine.dart` |
| Reports, operator permissions, vehicle categories, layout editing as daily tools | Missing or placeholder | `admin_reports_screen.dart`, `admin_permissions_screen.dart`, `admin_layout_editor_screen.dart` |

## Simulation

| Requirement | Status | Files |
| --- | --- | --- |
| Browser yard, not the phone | Done | `live_fleet_map.dart`, `simulation_dashboard_screen.dart` |
| At least 40 aligned slots | Done in the database: 30 car bays A-01..A-30 and 10 motorcycle bays B-01..B-10, each with a sensor. The painter uses a 960 by 420 yard | `supabase/migrations/20261203150000_forty_slot_yard.sql`, `yard_design.dart`, `twin_painter.dart` |
| Entry, exit, lanes, and a path that does not cut through a front bay | Partial. The main lane and two aisles are drawn. Approach paths use the lane and the gutter | `yard_design.dart` |
| Car and bike shapes | Done | `twin_painter.dart` |
| A sensor mark on each bay | Partial. The painter draws a status dot. Confirmed occupancy still comes from three readings through `process_sensor_event` | `twin_painter.dart` |
| A vehicle appears only from a real booking or manual entry | Done for the live yard. A reservation alone does not draw a car | `live_fleet_map.dart` |
| Queue of many arrivals, including 8 authorized and 2 rejected | Partial. The server fixture creates eight valid and two rejected bookings. Entry is `staff_open_entry`. The animation after that response was not recorded in the browser | `20261203160000_gate_authorization.sql`, `simulation_stage.dart` |
| Gate stays closed until the server accepts the token | Done for the yard queue. The engine waits on `awaitServer` until `staff_open_entry` returns. The unit test covers the wait | `simulation_engine.dart`, `staff_open_entry` |
| Used, expired, and cancelled tokens rejected | Done on the server. `TICKET_EXPIRED` and `TICKET_ALREADY_USED` were raised against the fixture and the denials can be written to `gate_events` | `20261203160000_gate_authorization.sql` |
| Pause, resume, speed, and a demonstration mode that does not write real bookings | Partial. Generate 5, Generate 10, Authorization test, and Reset demo call the server and touch only `FIX-` rows. Pause and speed are local. The Chrome run of the ten-vehicle animation was not recorded | `simulation_stage.dart`, `20261203170000_demo_gate_counts.sql` |
| Vehicles never share a slot | Done for bookings by the exclusion constraint, and in the demonstration by a claimed-bay set. The unit test refuses a second assignment to the same bay | booking exclusion in the schema, `simulation_engine.dart` |

## Sensors, bookings, and sync

| Requirement | Status | Files |
| --- | --- | --- |
| Reserved is not the same as physically occupied | Done. `physical_occupancy` and the booking exclusion are separate | `20261130170000_smartpark_schema.sql` |
| Half-open booking intervals and no double book | Done | booking helpers and exclusion constraint |
| No-show expiry | Done. A scheduled job expires missed bookings | `20261130170600_schedule_no_show_expiry.sql` |
| Check-in, park, pay, exit | Done through PostgreSQL functions. Demo wallet only | lifecycle migrations |
| Three matching sensor readings before occupancy changes | Done | `process_sensor_event` |
| Mobile and web share Supabase | Done for the signed-in client. A measured two-browser delay has not been recorded | `supabase_live_sync.dart` |

## Not claimed

Executed on 2026-12-03: 40 bays, generate 5, generate 10, one full park-pay-exit, driver forbidden from operator entry, a cancelled fixture booking rejected, a full yard refusing the fixture, and reset leaving the other 13 bookings. The engine unit tests passed. The route-guard test passed for the phone. Not executed: a signed-in Chrome recording of the ten-vehicle animation, a fresh phone booking, admin page click-through, and a two-browser delay. See `FINAL_TEST_REPORT.md` and `KNOWN_ISSUES.md`.

## Next implementation order

1. Sign in on the operator web yard, run Authorization test, register the two rejected vehicles, exit one, and record it.
2. Walk the driver phone once: book, show the QR, I'm here, pay, leave.
3. Replace a placeholder only when the demonstration needs that page.
