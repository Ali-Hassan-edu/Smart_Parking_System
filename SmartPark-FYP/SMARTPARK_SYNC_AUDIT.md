# SmartPark booking, yard, and UI audit

## Booking trace and root causes

- The mobile parking screen is `DriverHomeScreen` (`features/driver_dashboard/presentation/screens/driver_home_screen.dart`, `/driver/home`). `_bookSlot` opens the arrival window sheet and submits through `quoteBookingProvider` in `features/bookings/presentation/providers/booking_provider.dart`. `CreateBookingScreen` (`/driver/bookings/create`) also uses `createBookingProvider` → `CreateBooking` → `BookingRepositoryImpl`. `BookingRemoteDataSource` writes through `/rest/v1/rpc/create_booking` or `/rest/v1/rpc/allocate_booking`, reads `/rest/v1/bookings`, and stores the QR token locally. `ReviewBookingScreen` (`/driver/bookings/review`) previously selected the latest open booking rather than the exact submitted ID.
- The database writes `bookings`, `parking_tickets`, and `notifications` in one PostgreSQL transaction. The slot row lock and `bookings_no_overlap` constraint arbitrate conflicts. `slot_board` derives `currently_reserved` from `app_private.slot_is_reserved`; this is distinct from `parking_slots.physical_occupancy`. The original projection only marked reservations after the scheduled start, although “Arrive now” schedules two minutes ahead. It also stopped marking checked-in bookings reserved after their original interval elapsed.
- `SmartParkApp` watches `supabaseLiveSyncProvider` (`core/supabase/supabase_live_sync.dart`). Topic `smartpark-confirmed-state` listens to Postgres changes in `bookings`, `parking_slots`, `parking_sessions`, `entry_requests`, `gate_events`, `virtual_sensors`, `wallets`, `notifications`, and `alerts`. `liveRevisionProvider` drives driver bookings, bay, session and wallet reads. Live database inspection confirmed the publication and facility-scoped `bookings_select` policy. `profiles_select` does not expose customer profiles to operators; vehicle RLS exposes plates for active visits only.
- `OperatorDashboardScreen` (`/operator/dashboard`) fetched waiting `entry_requests` and `parking_sessions`, never newly created bookings. The waiting request is correctly created only when the pass is presented; it must not be used as a reservation feed. `OperatorPendingArrivalsScreen` (`/operator/arrivals`) did query `bookings`, but only through a one-shot `FutureBuilder`. On the dashboard, concurrent reloads could apply an older queue snapshot last, and the first globally active facility could mismatch the operator's assignment in `user_facility_access`.
- Legacy Express/Mongo is separate: `backend/src/app.js`, `routes.js`, `modules/bookings/booking.routes.js` and `booking.service.js` serve `/api/bookings` and publish `booking.created` to Socket.IO `facility:{id}` via `realtime/socket_server.js` and `publisher.js`; `gateway/occupancy_processor.js` publishes `slot.updated`. Neither is on the Flutter booking or yard path.

## Yard trace and root causes

- `/operator/live-parking`, `/operator/simulation`, and `/admin/simulation` mount `YardWorkspace` → `SimulationStage` → `features/simulation/domain/simulation_engine.dart` (not the older `domain/engines` stub). The engine owns queue ordering, route/traffic/gate animation, provisional bay claims, ticks, and its local log. `SimulationStage` reconciles `entry_requests` and `parking_sessions`, uses `staff_open_entry`, and sends simulator readings through `/rest/v1/rpc/process_sensor_event` before `confirm_vehicle_parked` or `complete_parking_session` via `ParkingLifecycleApi`. Supabase is authoritative. The administrator scenario library uses the same raw sensor RPC; the old `SimulationDashboardScreen` is not mounted by these routes.
- The yard used client wall-clock sequences, guessed the sensor from a bay code, ignored the sensor confirmation response, and set local recorded flags before I/O. Failed/partial writes could leave a vehicle visually parked or gone while its database session still needed confirmation. Pause stopped engine movement but not auto-approval or sensor dispatch. The ticker was disposed, but async callbacks could still access the widget after navigation. Server snapshots did not remove local vehicles whose server sessions had disappeared or completed in another client. Provisional slot claims were released on reverse-out before authoritative completion.
- Raw scenarios could change a booked bay while a visit was active. `confirm_vehicle_parked` itself checked session phase but did not check physical occupancy. The repair keeps standalone readings separate from authorized visit transitions and preserves the existing three-matching-reading rule.

## UI inventory and implementation scope

- Shared Flutter surfaces, not two independent web/mobile implementations: `/login` (`LoginScreen`), `/register` (`RegisterScreen`), `/admin/login` (`AdminLoginScreen`), `AuthHeader`, `AppTextField`, `PasswordField`, `PrimaryButton`, and `authSessionControllerProvider` / `AuthSessionRemoteDataSource` (`signInWithPassword`, `signUp`). Password recovery remains on the existing routes; public registration stays driver-only.
- Driver parking routes: `/driver/home`, `/driver/parking` (discovery), `/driver/facilities/:facilityId`, `/driver/parking-map/:facilityId`, `/driver/slots/:slotId`, `/driver/bookings/create`, `/driver/bookings/review`. The booked-bay flow lives on Driver Home, map/details pass a real bay ID into the booking form, and `/driver/notifications` and `/driver/history` provide driver activity/history.
- Operator console: `/operator/dashboard` currently has gate controls, `DriverVisitMap`, fleet preview, bay counts, and manual entry. `/operator/arrivals` is reservation intake; `/operator/logs` is the event feed, previously a raw gate/sensor list. The separate live yard/simulator shares `YardWorkspace`. `/admin/simulation/logs` (`SimulationEventLogsScreen`) has its own one-shot copy of that feed. Other existing operator destinations include `/operator/sessions`, `/operator/gates`, `/operator/verify-ticket`, `/operator/walk-in`, `/operator/exit-validation`, `/operator/alerts`, and `/operator/profile`; their routing and operations remain intact.
- Design basis: `design/google_stitch/DESIGN.md` and `SCREEN_MAPPING.md`. Apply the navy/teal operational palette, status semantics, responsive spacing and restrained motion to the routed auth, driver parking/confirmation, operator dashboard/arrivals, and log surfaces. `apps/smartpark/build/web/index.html` is generated; Flutter source is the edit surface.

## Implementation and contract changes

- Booking writes still use `create_booking` and `allocate_booking` with their existing payload and response. No duplicate reservation table or Socket.IO bridge was added. Near-term reservations now appear as reserved during the existing early-entry window. Committing one publishes a slot refresh without changing physical occupancy or sharing driver information with other drivers. Future reservations are visible immediately to staff and block their own intervals. A checked-in visit holds its bay through completion. A unique index plus an admission check prevents two simultaneous visits to the same bay.
- `staff_booking_feed(p_facility_id, p_confirmed_only)` is a read-only, facility-authorized RPC returning reference, slot ID/code, driver display name, plate, facility, status, test marker, creation/update timestamps and scheduled arrival. Profile, vehicle, and booking RLS policies are unchanged. The activity timeline shows creation and, separately, the latest lifecycle status. It is not a full historical audit of every intermediate status. The dashboard gate queue still reads `entry_requests` separately.
- `staff_commit_yard_transition(p_session_id, p_transition)` accepts `park` or `exit` against an authorized visit. It resolves the configured sensor, reserves sequences under lock, processes three readings, and commits the sensor, slot, session, and receipt changes together. Calls with a previously committed transition are idempotent. `process_sensor_event` retains its existing public signature; unassociated occupancy readings now return `BOOKED_BAY_PROTECTED` when the bay has an active booking. Heartbeat behavior remains unchanged. Gate-test cleanup resets only bays still held by active test visits.
- Realtime uses the existing publication with an authenticated `smartpark-confirmed-state-*` channel. Inserts/updates trigger batched refresh; subscribe/reconnect fetches a fresh snapshot, and a 30-second fallback reconciles deletes, missed events, and time-based holds. Driver/console loading, empty, retry, and status states are source-backed. The new confirmation route query parameter is optional, preserving existing route links.

## Exact files changed

Paths in the four Flutter groups below are relative to `apps/smartpark/lib/` unless stated otherwise.

Booking sync and authority:
- `core/routing/driver_routes.dart`
- `core/supabase/supabase_gateway.dart`
- `core/supabase/supabase_live_sync.dart`
- `features/bookings/presentation/screens/create_booking_screen.dart`
- `features/operator_dashboard/data/operator_feed_api.dart`
- `features/operator_dashboard/presentation/providers/operator_feed_provider.dart`
- `supabase/migrations/20261204175224_live_booking_and_yard_transitions.sql` (repository root)
- `supabase/tests/booking_yard_flow.sql` (repository root)

Simulation:
- `features/sessions/data/parking_lifecycle_api.dart`
- `features/simulation/domain/simulation_engine.dart`
- `features/simulation/presentation/screens/simulation_event_logs_screen.dart`
- `features/simulation/presentation/screens/simulation_scenarios_screen.dart`
- `features/simulation/presentation/screens/yard_workspace.dart`
- `features/simulation/presentation/widgets/simulation_stage.dart`
- `apps/smartpark/test/unit/simulation/simulation_engine_test.dart` (repository root)

Mobile UI and shared auth:
- `features/authentication/presentation/providers/auth_session_provider.dart`
- `features/authentication/presentation/screens/admin_login_screen.dart`
- `features/authentication/presentation/screens/login_screen.dart`
- `features/authentication/presentation/screens/register_screen.dart`
- `features/authentication/presentation/widgets/auth_workspace.dart`
- `features/bookings/presentation/screens/review_booking_screen.dart`
- `features/driver_dashboard/presentation/screens/driver_home_screen.dart`
- `features/notifications/presentation/screens/notifications_screen.dart`
- `features/parking/presentation/screens/live_parking_map_screen.dart`
- `shared/widgets/buttons/primary_button.dart`
- `shared/widgets/inputs/app_text_field.dart`
- `shared/widgets/inputs/password_field.dart`
- `shared/widgets/status/status_badge.dart`
- `apps/smartpark/test/widget/authentication/auth_workspace_test.dart` (repository root)
- `apps/smartpark/test/widget/authentication/phone_layout_test.dart` (repository root)

Web operator UI and shared activity:
- `features/guidance/presentation/widgets/driver_visit_map.dart`
- `features/operator_dashboard/presentation/screens/operator_activity_logs_screen.dart`
- `features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart`
- `features/operator_dashboard/presentation/screens/operator_pending_arrivals_screen.dart`
- `features/operator_dashboard/presentation/widgets/operator_booking_feed.dart`
- `features/operator_dashboard/presentation/widgets/operator_event_feed.dart`
- `shared/widgets/data/activity_entry.dart`
- `apps/smartpark/test/widget/operator/operator_dashboard_screen_test.dart` (repository root)

Documentation: `SMARTPARK_SYNC_AUDIT.md`, `IMPLEMENTATION_STATUS.md`.

## Manual verification

The hosted SmartPark-FYP demo database now has the yard and multi-bay changes. Its migration history records them as `20261204183854_live_booking_and_yard_transitions` and `20261204184242_reserve_multiple_bays`; do not reapply the local copies to that project. Both rollback-only SQL tests passed there. The multi-bay contract is `reserve_multiple_bays(facility, vehicle IDs, arrival, departure, optional first bay)`. It writes one canonical booking, notification, and gate pass per vehicle in one transaction. Other bays are assigned from compatible inventory. Open each visit from **My bookings** for its status, wallet payment, exit, and receipt.

Follow-up regression coverage: `supabase/tests/multiple_bays.sql` checks ownership, compatibility, distinct passes, staff visibility, and rollback on a conflict. Flutter widget tests under `test/widget/bookings/` and `test/widget/parking/mobile_map_prediction_test.dart` cover the quantity form, exact visit selection, demo-wallet and exit actions, map geometry and narrow forecast filters. `test/unit/receipt_pdf_content_test.dart` verifies the generated PDF. On Android, **Save PDF** opens the system document picker and **Share PDF** opens the native share sheet. In Chrome, **Download PDF** saves the same document. In the operator yard, the retry message explains what has not been confirmed instead of displaying PostgREST errors.

1. Apply `20261204175224_live_booking_and_yard_transitions.sql` in a seeded test Supabase project and use the matching Flutter revision for both clients (see [Supabase setup](documentation/setup/SUPABASE_SETUP.md)). Run `booking_yard_flow.sql` there; it asserts canonical persistence, conflict handling, facility access, protected readings, a failed park and retry, and one receipt on repeated completion. It rolls back test writes.
2. With two separate client sessions, open the mobile driver parking screen and the web operator dashboard for an assigned facility. Add a vehicle if needed. Reserve a bay with **Arrive now**. Without refreshing the operator page, check the reference, bay, driver/plate, booking/arrival time and Confirmed status under **Recent reservations** and **Pending arrivals**. Check **Recent activity** for its creation, and confirm the same bay is Reserved while the gate is idle. Two drivers trying the same overlapping bay should get only one booking; the losing request should see a conflict.
3. Disconnect the operator browser, create or cancel a reservation on the driver, then reconnect and reload the operator page. Verify the current list and status recover both ways. Test a future booking: it appears immediately in staff lists while the bay can still be available outside that window. Verify an unassigned operator cannot see the booking.
4. On mobile tap **I'm here**. Open the live yard and approve the waiting pass. Pause/resume and change speed mid-movement, then check one Parked confirmation on both clients. Pay with the demo wallet and tap **Leave parking**. The bay stays held until the exit completes; verify the free bay, completed booking, and single receipt. While a customer reservation is active, try a standalone sensor scenario against its bay and verify rejection. Start and clear gate fixtures; customer visits must remain unchanged. Navigate away during a moving vehicle, reopen the yard, and verify it reconciles the server's phase. Test transient network failure, then use the visible retry instead of expecting a false success.
5. On phone size and desktop, verify public login/register and staff login, invalid form input, password visibility, keyboard flow, submit progress/failure, and navigation between driver and staff entrances. Verify mobile bay selection and exact booking confirmation, notification timestamps/read states, and desktop console resizing and log filters. Enable reduced motion and verify decorative fades and preview motion are suppressed while server-backed yard controls still work.
