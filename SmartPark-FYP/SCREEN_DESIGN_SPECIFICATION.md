# Screen design specification

Audit date: 2026-12-03. Updated after the full-page yard, the booking confirmation screen, and the availability board. Status describes what the screen does when opened, not what its name suggests.

The project is one Flutter application, `apps/smartpark`. It is not three codebases.

| Experience | Where it runs | Who uses it |
| --- | --- | --- |
| Driver | Android phone | `driver` only |
| Admin | Chrome at the staff sign-in | `administrator` only |
| Operator | Chrome at the staff sign-in | `operator` only |

A phone sign-in for staff does not open the dashboards. It opens **Staff on the web** and tells that person to use the browser. The Node service under `backend/` is in the repository and is not the running authority. Supabase is the authority.

Shared visual rules are in [Design system](#design-system). Do not invent a second palette.

## Driver screens that perform work

| Screen | Role | Purpose | Main pieces | Actions | Data | Goes to | Status | Improvement |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Splash | Any | Start and restore the session | Logo | None | Auth session | Login, driver home, or staff notice | Working | None for the driver path |
| Onboarding | Signed out | Introduce the app | Pages, Skip, Next | Skip, Next | None | Login | Working | Keep. It is not the parking flow |
| Sign in | Driver | Sign in | Email, password | Sign in, Create account, Forgot password | Supabase Auth, `profiles` | Driver home | Working | Staff sign-in is hidden on the phone, which is correct |
| Create account | New driver | Register | Name, email, password | Create account | Signup creates a driver profile and a demo wallet | Sign in | Working | Do not let this screen create operators |
| Parking bays | Driver | See capacity and reserve a free bay | Counts, bay grid, one primary action | Tap a free bay, I'm here, Pay, Leave, Cancel | Facilities, slots, bookings, vehicles, active session | Checkout, receipt, add vehicle | Working | Booking is immediate. Add a confirm step that repeats free, reserved, occupied, and capacity before save |
| My bookings | Driver | See this driver's bookings | Month calendar, cards, status | Create booking | Own bookings | Create booking | Working | Upcoming, active, completed, and cancelled are not separate screens |
| Create booking | Driver | Longer booking form | Facility, slot, vehicle, times | Submit | Quote and create booking | My bookings | Partial | Home booking does not use this form. One path should own date and time |
| QR ticket | Driver | Show the gate token | QR image, reference, times | Back | Ticket token from device storage, booking row | Back | Working | The database stores only the token hash |
| Checkout | Driver | Pay the demo fee | Amount, wallet | Pay | `quote_checkout`, `pay_parking_session`, wallet | Driver home | Working | Demo wallet only. Do not add a real card processor |
| Receipt | Driver | Show the completed visit | Receipt fields | Back | `receipts` | Home | Working | Keep |
| My vehicles | Driver | List plates | Cards | Add, edit | Own vehicles | Add vehicle, edit vehicle | Working | Car and motorcycle exist. A third type is not an admin-managed list |
| Add / edit vehicle | Driver | Save a plate and type | Form | Save | `vehicles` | My vehicles | Working | Keep |
| Wallet | Driver | Demo balance and top-up | Balance | Add demo funds | `wallets` | Add demo funds | Working | Label it as a demonstration wallet |
| Profile | Driver | Account card and links | Name, email, role | Settings, sign out | `profiles` | Settings, login | Working | Keep |
| Settings | Driver | Account and parking notes | Grouped rows | Sign out | Profile, local appearance | Login | Working | Keep |
| Notifications | Driver | Read notices | List | Open a row | `notifications` | Details if present | Partial | No outside email or push |
| Parking history | Driver | Past visits | List | Open a visit | Completed sessions and receipts | Receipt | Partial | A separate history-details screen is a placeholder |
| Busy hours | Driver | Facility forecast | Chart or list | None | Predictions for the facility | None | Partial | Do not treat it as a booking |
| Parking guidance | Driver | Status of one booking | Text and actions | I'm here, Pay, Leave | Booking, session | Checkout, receipt | Working | No vehicle is drawn here. The yard is in the browser |

## Operator screens that perform work

These open in the browser after staff sign-in. Sidebar: `operator_sidebar.dart`.

| Screen | Role | Purpose | Main pieces | Actions | Data | Goes to | Status | Improvement |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Staff sign in | Operator or admin | Sign in | Email, password | Sign in | Auth and `profiles.role` | Operator dashboard or admin dashboard | Working | Keep off the phone |
| Operator dashboard | Operator | Run one visit on the yard | Headline, yard, action, manual entry | Detect and authorize, Collect fee, Manual entry, Exit | Bookings, sessions, slots | Same screen | Partial | Animates the selected authorized visit. No waiting queue and no rejected vehicle held outside the gate |
| Live map | Operator | Full-page yard | Header, counts, large yard, incoming list, gate events | Authorize, check a pass, manual entry | Sessions, confirmed bookings, gate events, slots | Operator dashboard, verify, walk-in | Partial | The yard fills the page. There is still no hold box for a rejected vehicle |
| Pending arrivals | Operator | List bookings that have not entered | Record cards | Open a row | Confirmed bookings | Dashboard | Partial | Not a visual queue |
| Verify ticket | Operator | Check a booking token | Scanner or code field | Validate | Ticket hash, booking window | Dashboard | Partial | Server validates. The yard does not show a closed gate for a bad token |
| Walk-in | Operator | Admit an unknown plate | Plate, car or bike, free bay | Save | `staff_manual_entry` | Dashboard | Working | Unknown plates are held by the yard account. A known plate keeps its driver |
| Active sessions | Operator | List open visits | Cards or table | Open | Sessions | Dashboard | Partial | Read-only list |
| Entry gate / Exit check | Operator | Gate records | Lists | Actions where the screen is wired | Gate events, sessions | Dashboard | Partial | The moving gate the driver sees is the yard painter, not these pages |
| Simulator | Operator | Scripted one-vehicle twin | Yard, token field, speed, pause | Play the script | Slots, one booking | None | Partial | Pause and speed exist for one vehicle. This is not the ten-vehicle demonstration |
| Alerts | Operator | Sensor and operations alerts | List | None | `alerts` | None | Partial | Not tied to a rejected vehicle |
| Logs | Operator | Recent staff actions | List | None | `audit_logs` | None | Partial | Keep as the record, not as the simulation |
| Profile | Operator | Account | Card, sign out | Sign out | Profile | Staff sign in | Working | Keep |

## Admin screens that perform work

Sidebar: `admin_sidebar.dart`. The same browser app, administrator role.

| Screen | Role | Purpose | Main pieces | Actions | Data | Goes to | Status | Improvement |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Admin dashboard | Admin | Slot counts and the live yard | Counts, `LiveFleetMap` | Menu, sign out | Slots, sessions | Live map | Partial | Counts are live. It is not the full statistics board in the specification |
| Live map | Admin | Same yard as the operator live map | Yard | None | Sessions, slots | None | Partial | View only |
| Facilities | Admin | The one facility | Record list | Open | `facilities` | Details | Partial | One facility, SmartPark Central. Adding a second site is not the current flow |
| Floors, zones, bays | Admin | Read the structure | Cards or table | Open a row | Floors, zones, slots | Details | Partial | The 40 bays are data, not an editor that builds a new layout |
| Layout | Admin | Drag bay positions | Board | Move a bay | Slot geometry | None | Partial | Coordinates must stay on the 960 by 420 yard |
| Reservations | Admin | Booking list | Cards or table | Open | Bookings | Calendar, details | Partial | Read path works. Cancel-from-admin is a placeholder |
| Calendar | Admin | Month of bookings | Month, list | None | Bookings | None | Working | Keep |
| Sessions | Admin | Session list | Records | Open | Sessions | Details where wired | Partial | Several session sub-pages are placeholders |
| Digital twin | Admin | One-vehicle script with speed and pause | Yard, controls | Start, pause, token | Slots, one session | None | Partial | Not a queue, not ten vehicles, and not a safe demo mode separated from live rows |
| Sensors | Admin | Sensor list | Records | Open | `virtual_sensors` | Details | Partial | Health pages beyond the list are placeholders |
| Pricing, transactions, refunds | Admin | Demo money records | Lists | Open | Pricing rules, payments, refunds | Details | Partial | Demo wallet only. Editing a rule that is in use is not finished |
| Users | Admin | Profiles | List | Open | `profiles` | Details | Partial | Add user, edit user, and blocked users are placeholders. Role changes belong in the database, not in a form that trusts the client |
| Roles | Admin | Role list | List | None | Role definitions | Permissions | Partial | The permissions screen is a placeholder. Real checks are `profiles.role` and `user_facility_access` |
| Analytics, forecast, reports | Admin | Charts and exports where the screen reads Supabase | Charts, lists | Export where wired | Aggregates | None | Partial | Peak hours, revenue, and utilization sub-pages are placeholders |
| Settings and profile | Admin | Account | Card | Sign out | Profile | Staff sign in | Working | Security and simulation settings screens are placeholders |

## Placeholder screens

About one hundred route screens return `PlaceholderScreen` and show the sentence "This section is not part of the current facility flow." They have a title and a back button. They do not load facility data and their buttons do not change bookings, gates, or sensors.

Treat every one of those files as **not implemented**. Do not describe them as features. Examples that the specification might be mistaken for finished work: past bookings, select a slot, ticket details, add user, permissions, simulation settings, event logs, fullscreen simulation, vehicle entry, vehicle exit, full capacity, sensor failure, and the admin gate pages.

A placeholder should stay a placeholder until that step is actually part of the driver, operator, or admin flow. Do not restyle it and call it done.

## Missing screens

These experiences are not in the app, even as a working page.

| Screen | Platform | Role | Purpose |
| --- | --- | --- | --- |
| Booking confirm | Phone | Driver | Repeat live free, reserved, occupied, and capacity, then save |
| Entry queue | Browser | Operator | Ten vehicles waiting outside the gate, with plate, booking, and authorization |
| Rejection hold | Browser | Operator | Unauthorized vehicle stopped, reason visible, gate closed |
| Manual assign after rejection | Browser | Operator | Pick a free bay of the right type and admit that held vehicle |
| Ten-vehicle demonstration | Browser | Operator | Run the scripted case without pretending the result was a normal driver booking |

## Design system

Keep the current theme. Files: `app_colors.dart`, `app_typography.dart`, `app_spacing.dart`, `app_dimensions.dart`, `light_theme.dart`.

**Color.** Navy `#021625` for bars and sidebars. Teal `#147D78` for the primary action. Page background `#F8F9FF`, cards white, body text `#0B1C30`, secondary text `#43474C`, border `#E2E8F0`. Bay states: free `#239B63`, reserved `#D99A28`, occupied `#D94C4C`, closed `#94A3B8`. The app is forced to light mode.

**Type.** Platform font until Inter files exist. Headlines 22–28, weight 700. Body 16 on driver screens that the driver must read, 14 for secondary lines. Buttons 15, weight 700.

**Space.** 4, 8, 12, 16, 24, 32, 48. Screen padding is 16 on the phone and 16–24 on staff pages. Cards use a 16 radius. Inputs and buttons use a 12 radius.

**Buttons.** One filled primary action per step, at least 48 pixels tall. A second action is outlined, not a second filled button. Destructive actions stay in a confirm dialog.

**Navigation.** Phone: bottom bar under 800 pixels wide, drawer from the menu button. Browser staff: navy sidebar, 264 pixels, icon-only at the collapsed width. The drawer is hidden at 1024 pixels and wider because the sidebar is visible. Staff and driver do not share a navigation list.

**Tables.** Under 800 pixels, staff lists are cards. At 800 and above they are tables. Dates are written as a calendar day and a clock time, never as a raw timestamp.

**Status.** A short word and the bay color. Do not show enum names such as `checked_in` or `SENSOR_ERROR` as the label.

**Yard layout.** The simulation is the wide band under the operator headline, with a side column for the selected visit on a wide window. Statistics sit above the yard: total, free, reserved, occupied, incoming. The queue, when it is built, sits outside the entry gate, not on top of the bays.

**Phone.** The driver home is a single column: headline, counts, bay grid, one button. No moving car.
