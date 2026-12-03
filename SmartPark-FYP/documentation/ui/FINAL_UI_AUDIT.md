# Final UI audit

Statuses:

- Implemented: the Flutter screen follows the Stitch hierarchy and still uses live Supabase data.
- Visually verified: a rendered screenshot was compared with the reference.
- Blocked: the rendered comparison could not be completed.

No reference is marked visually verified. The app was not captured into `documentation/ui/implemented_screens/` because this environment had no signed-in driver session to render the protected screens.

`flutter analyze` in `apps/smartpark` completed with no issues after this layout pass.

| Reference | Source | Dart file | Status | Differences resolved | Remaining difference | Data | Navigation |
|---|---|---|---|---|---|---|---|
| Active session and gate pass | `screen(1).png` | `features/sessions/presentation/screens/active_session_screen.dart` | Implemented | Gate-pass card, navy elapsed meter, plate, wallet, end-parking action | Indoor wayfinding, valet, and NFC actions are not product features | Live session RPC and device token | Checkout and QR routes |
| Add vehicle | `screen(2).png` | `features/vehicles/presentation/widgets/vehicle_form.dart` | Implemented | Type tiles, plate preview, paired make and model fields | Nickname and default checkbox are not on the form | Existing vehicle save | Existing add and edit routes |
| Booking conflict | `screen(3).png` | `features/bookings/presentation/screens/create_booking_screen.dart` | Implemented | Server conflict text is shown in a warning card | Not a separate illustrated conflict page | `create_booking` error | Stays on review |
| Booking details | `screen(4).png` | `features/bookings/presentation/screens/booking_details_screen.dart` | Implemented | Detail card, estimate, pass, and cancel | Screenshot facility names are not copied | Booking row for the signed-in user | Pass and cancel |
| Booking success | `screen(5).png` | `features/tickets/presentation/screens/qr_ticket_screen.dart` | Implemented | Confirmed title and digital pass card | Arrival illustration is not copied | Issued ticket token | Existing QR route |
| Cancel reservation | `screen(6).png` | `features/bookings/presentation/screens/booking_details_screen.dart` | Implemented | Confirmation dialog before `cancel_booking` | Dialog is a standard alert, not a custom sheet | Server cancellation | Booking details |
| Driver home | `screen(7).png` | `features/driver_dashboard/presentation/screens/driver_home_screen.dart` | Implemented | Greeting, vehicle switch, search, filters, session meter, free-bay and wallet metrics, facility cards | Fictional malls, payment brands, and offline-NFC copy are omitted | Vehicles, bookings, session, wallet, slots | Discovery, vehicles, wallet, session, pass |
| Driver wallet | `screen(8).png` | `features/wallet/presentation/screens/wallet_screen.dart` | Implemented | Navy balance, four demo amounts, activity rows | Raast, JazzCash, cards, and transfer actions are omitted | Demo wallet and transactions | Top-up calls `add_demo_funds` |
| Remove vehicle | `screen(9).png` | `features/vehicles/presentation/screens/my_vehicles_screen.dart` | Implemented | Confirmation dialog before deletion | Dialog is a standard alert | `deleteVehicle` | My vehicles |
| Offline map | `screen(10).png` | `features/parking/presentation/screens/parking_map_offline_screen.dart` | Implemented | Offline banner over the cached facility board | Bay cards are the existing board, not a greyed Stitch grid | Last readable layout | Screen is informational |
| Live parking map | `screen(20261130-162618).png` | `features/parking/presentation/screens/live_parking_map_screen.dart` | Implemented | Count chips, type filters, bay cards | Lane, barriers, and zoom controls are not drawn | Live slots | Reserve goes to review booking |
| Interactive bay selection | `screen(20261130-162629).png` | `features/parking/presentation/screens/live_parking_map_screen.dart` | Implemented | Selected bay opens a reserve panel | No per-bay price on the card | Live slots | Create booking with facility and slot |
| My vehicles | `screen(20261130-162639).png` | `features/vehicles/presentation/screens/my_vehicles_screen.dart` | Implemented | Plate card, default, edit, remove | No ANPR chip | Vehicle list | Edit, default, remove |
| Facility full | `screen(20261130-162649).png` | `features/facilities/presentation/screens/parking_discovery_screen.dart` | Implemented | A facility with no reservable bays is labeled full | No waitlist | Live slot counts | Facility details |
| Parking discovery | `screen(20261130-162658).png` | `features/facilities/presentation/screens/parking_discovery_screen.dart` | Implemented | Search, car and motorcycle filters, availability | No distance or list/map toggle | Facilities and slots | Details and home filters |
| Facility details | `screen(20261130-162707).png` | `features/facilities/presentation/screens/parking_facility_details_screen.dart` | Implemented | Photo, occupancy bar, visit steps, map action | Tariff table is not invented | Facility and slots | Live map |
| Review booking | `screen(20261130-162717).png` | `features/bookings/presentation/screens/create_booking_screen.dart` | Implemented | Review title, estimate, and confirm | Layout is a form, not a receipt summary | Quote and create booking | Success opens the pass |
| Search filters | `screen(20261130-162726).png` | `features/facilities/presentation/screens/parking_discovery_screen.dart` | Implemented | All, car, and motorcycle chips, including the home query | No separate filter sheet | Slot type filter | Discovery |
| Selected available slot | `screen(20261130-162803).png` | `features/parking/presentation/screens/live_parking_map_screen.dart` | Implemented | Available bays can be reserved | Selected styling is a teal border | `slotCanBeReserved` | Create booking |
| Occupied slot | `screen(20261130-162814).png` | `features/parking/presentation/screens/live_parking_map_screen.dart` | Implemented | Occupied bays stay non-reservable | Another driver's plate is not shown | Occupancy from slots | Reserve stays disabled |

Responsive checks at 360, 390, 412, 430, 1024, 1280, and 1440 pixels were not executed against a running session.

Screenshot evidence: none. Status for visual verification is Blocked.
