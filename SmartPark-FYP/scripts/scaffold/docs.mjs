import { mkdirSync, readdirSync, statSync, writeFileSync } from 'node:fs';
import { dirname, join, relative } from 'node:path';
import { fileURLToPath } from 'node:url';
import {
  requiredAdminScreens,
  requiredDriverScreens,
  requiredOperatorScreens,
  requiredSimulationScreens,
  screens,
} from './catalog.mjs';

const root = join(fileURLToPath(new URL('.', import.meta.url)), '..', '..');
const files = new Map();

function add(path, contents) {
  files.set(path, contents.endsWith('\n') ? contents : `${contents}\n`);
}

function walk(dir, skip, acc = { dirs: 0, files: 0, dart: 0, js: 0, screens: 0 }) {
  for (const name of readdirSync(dir)) {
    if (skip.has(name)) continue;
    const full = join(dir, name);
    const info = statSync(full);
    if (info.isDirectory()) {
      acc.dirs += 1;
      walk(full, skip, acc);
    } else {
      acc.files += 1;
      if (name.endsWith('.dart')) acc.dart += 1;
      if (name.endsWith('.js')) acc.js += 1;
      if (full.includes(`${join('presentation', 'screens')}`) && name.endsWith('.dart')) acc.screens += 1;
    }
  }
  return acc;
}

const skip = new Set(['node_modules', '.dart_tool', 'build', '.git', '_archive', 'coverage', '.gradle', '.idea']);
const counts = walk(root, skip);
const featureDir = join(root, 'apps', 'smartpark', 'lib', 'features');
const features = readdirSync(featureDir).filter((name) => statSync(join(featureDir, name)).isDirectory());
const backendModules = readdirSync(join(root, 'backend', 'src', 'modules')).filter((name) =>
  statSync(join(root, 'backend', 'src', 'modules', name)).isDirectory(),
);
const engines = readdirSync(join(root, 'apps', 'smartpark', 'lib', 'features', 'simulation', 'domain', 'engines')).filter((name) => name.endsWith('.dart'));
const events = readdirSync(join(root, 'apps', 'smartpark', 'lib', 'features', 'simulation', 'domain', 'events')).filter((name) => name.endsWith('.dart'));
const routed = screens.filter((screen) => screen.route);

const collections = [
  ['users', 'Account identity. Email is unique. Passwords are stored only as hashes in a later phase.'],
  ['vehicles', 'Driver vehicles. Plate numbers are demonstration values in fixtures.'],
  ['facilities', 'Parking sites.'],
  ['floors', 'Floors belonging to one facility.'],
  ['zones', 'Zones belonging to one floor.'],
  ['parking_slots', 'Bays. Commercial status, occupancy, and sensor health are separate fields. Slot code is unique within a facility.'],
  ['parking_layouts', 'Editor layout documents. They do not confirm occupancy.'],
  ['bookings', 'Reservations. Overlap prevention needs an atomic server operation and is not implemented.'],
  ['tickets', 'QR or manual codes. Ticket identifiers are unique. Reuse is rejected in a later phase.'],
  ['parking_sessions', 'Entry and exit timestamps used later for billing.'],
  ['gates', 'Virtual entry and exit gates.'],
  ['gate_events', 'Authorization and animation facts, stored separately.'],
  ['pricing_rules', 'Hourly rates in minor units and peak multipliers.'],
  ['payments', 'Simulated wallet payments only. No card network.'],
  ['wallets', 'Demonstration balances in minor units.'],
  ['wallet_transactions', 'Append-only demo ledger.'],
  ['receipts', 'Issued after a recorded payment. Not generated yet.'],
  ['sensors', 'Virtual sensors. Device identifiers are unique.'],
  ['sensor_events', 'Readings and heartbeats. Event identifiers are unique.'],
  ['alerts', 'Operator and administrator alerts.'],
  ['notifications', 'User notifications.'],
  ['occupancy_snapshots', 'Historical weekday and hour counts for a later average.'],
  ['predictions', 'Predicted availability, stored apart from confirmed availability.'],
  ['reports', 'Requested exports. Generation is not implemented.'],
  ['audit_logs', 'Administrative actions. Not written yet.'],
];

for (const [name, summary] of collections) {
  add(
    `database/schemas/${name}.md`,
    `# ${name}

${summary}

Phase 1 provides a Mongoose scaffold only. No migration has created this collection, and no API writes to it.

Timestamps that are persisted later must be UTC. Money fields use integer minor units.
`,
  );
}

add(
  'database/README.md',
  `# Database

MongoDB is the proposed database. Using it for the final demonstration still needs supervisor approval. Phase 1 does not connect successfully as part of the scaffold contract: the server may try ` + '`MONGODB_URI`' + ` with a short timeout and continues to listen if MongoDB is absent.

## Collections

${collections.map(([name]) => `- [${name}](schemas/${name}.md)`).join('\n')}

Parking history is derived from ` + '`parking_sessions`' + ` and is not a separate collection. Roles are fields on users; a ` + '`roles`' + ` Mongoose model exists only as a scaffold.

## Not done

- Indexes are documented in [indexes/README.md](indexes/README.md) and are not applied.
- Fixtures in [fixtures](fixtures) are local demonstration data. They are not inserted.
- Overlapping bookings cannot be prevented by a read-before-insert check. That needs an atomic server-side operation, which is not implemented.
- No migration has been applied. See [migrations/README.md](migrations/README.md).
- The diagram in [erd/README.md](erd/README.md) is a proposal, not a finalized model.
`,
);

add(
  'database/indexes/README.md',
  `# Proposed indexes

These indexes are not created.

- Unique index on users.email.
- Unique index on sensors.deviceId.
- Unique compound index on parking_slots.facilityId + parking_slots.code.
- Unique index on sensor_events.eventId and gate_events.eventId.
- Unique index on tickets.code.
- Booking availability: facilityId + slotId + status + scheduledArrivalAt + scheduledDepartureAt.
- Active sessions: facilityId + status + slotId.

A unique index does not by itself make overlapping reservations safe. Two pending bookings can still be inserted unless the write is atomic with the overlap predicate.
`,
);

add(
  'database/migrations/README.md',
  `# Migrations

No migration has been written or applied. Mongoose schemas in ` + '`backend/src/modules`' + ` are scaffolds and are not loaded by the request path.
`,
);

add(
  'database/erd/README.md',
  `# Entity relationships

Proposed, not finalized.

- A user has many vehicles, bookings, sessions, and one wallet.
- A facility has floors, zones, slots, gates, sensors, and pricing rules.
- A booking may become one session. A session may become one payment and one receipt.
- A slot has one current occupancy status and one sensor health status. Those are not the booking status.
- Simulation events are proposals until the device gateway accepts them.

The diagram files under documentation/diagrams are outlines for the report. They are not generated from the database.
`,
);

add(
  'database/seeds/README.md',
  `# Seeds

` + '`scripts/seed_database.ps1`' + ` does not connect to MongoDB and does not insert fixtures. ` + '`backend/src/seeds/seed.js`' + ` throws if it is called.

Fixtures live in [../fixtures](../fixtures). Emails use the ` + '`.test`' + ` domain and the shared password string is a marker, not a credential that should be reused outside this laptop.
`,
);

const groups = [...new Set(screens.map((screen) => screen.group))];
const inventory = groups
  .map((group) => {
    const rows = screens
      .filter((screen) => screen.group === group)
      .map((screen) => `| ${screen.className} | ${screen.path} | ${screen.route || '—'} |`)
      .join('\n');
    return `## ${group}\n\n| Class | File | Route |\n| --- | --- | --- |\n${rows}`;
  })
  .join('\n\n');

add(
  'SCREEN_INVENTORY.md',
  `# Screen inventory

Generated from ` + '`scripts/scaffold/catalog.mjs`' + `. Counts: ${screens.length} screen files, ${requiredDriverScreens.length} driver, ${requiredAdminScreens.length} administrator, ${requiredOperatorScreens.length} operator, ${requiredSimulationScreens.length} simulator. ${routed.length} of those files have a GoRouter path. Sheets and alternate states share a parent route.

Every screen renders ` + '`PlaceholderScreen`' + ` except the splash screen, which also links to the role shells. The screen gallery is compiled only when ` + '`dart.vm.product`' + ` is false.

${inventory}
`,
);

function tree(dir, depth, prefix = '') {
  if (depth < 0) return '';
  const names = readdirSync(dir)
    .filter((name) => !skip.has(name) && name !== 'pubspec.lock' && name !== 'package-lock.json')
    .sort();
  return names
    .map((name) => {
      const full = join(dir, name);
      const isDir = statSync(full).isDirectory();
      const line = `${prefix}${name}${isDir ? '/' : ''}`;
      if (!isDir || depth === 0) return line;
      const child = tree(full, name === 'lib' || name === 'src' ? depth : depth - 1, prefix + '  ');
      return child ? `${line}\n${child}` : line;
    })
    .join('\n');
}

add(
  'PROJECT_STRUCTURE.md',
  `# Project structure

Counts below exclude ` + '`node_modules`' + `, ` + '`.dart_tool`' + `, ` + '`build`' + `, ` + '`.git`' + `, and ` + '`_archive`' + `.

| Item | Count |
| --- | ---: |
| Folders | ${counts.dirs} |
| Dart files | ${counts.dart} |
| JavaScript files | ${counts.js} |
| Flutter screen files | ${counts.screens} |
| Driver screens | ${requiredDriverScreens.length} |
| Administrator screens | ${requiredAdminScreens.length} |
| Operator screens | ${requiredOperatorScreens.length} |
| Simulator screens | ${requiredSimulationScreens.length} |
| Feature modules | ${features.length} |
| Backend modules | ${backendModules.length} |
| Simulation engine files | ${engines.length} |
| Simulation event files | ${events.length} |

Feature modules: ${features.join(', ')}.

Backend modules: ${backendModules.join(', ')}.

Open the Flutter application from ` + '`apps/smartpark`' + `. Open the API from ` + '`backend`' + `.

\`\`\`text
${tree(root, 1)}
\`\`\`
`,
);

add(
  'IMPLEMENTATION_STATUS.md',
  `# Implementation status

Phase 1 is scaffolding. Business behaviour listed in the project brief is not implemented.

| Area | Status |
| --- | --- |
| Flutter application shell, theme, routing, placeholder screens | Scaffolded |
| Screen gallery | Development builds only |
| Simulation clock | Controllable clock only. Movement, gates, and sensors are not simulated |
| Other simulation engines | Interfaces that throw |
| Authentication and authorization | Fail closed. HTTP 401. No tokens are issued |
| Public auth routes | HTTP 501, success is not true |
| Device gateway | Structural validation only. Valid events are not accepted |
| Background jobs | Registered and disabled. Nothing is scheduled |
| Socket.io | Connections are rejected |
| MongoDB | Not integrated. Connection failure does not block the process |
| Payments | Not implemented. No card processing |
| Prediction, billing, offline sync, occupancy debounce | Not implemented. Tests are skipped |

Validation results are recorded at the bottom of this file after the commands in section 35 of the brief have been run. Do not treat a row above as a passed product test.

## Validation

Pending. This section is replaced after the commands actually run.
`,
);

add(
  'DEVELOPMENT_ROADMAP.md',
  `# Development roadmap

## Phase 1 — current

Project structure, placeholder UI, fail-closed API, contracts, and documentation. No confirmed parking state is produced.

## Phase 2 — proposed

1. Authentication with hashed local passwords and role checks. Keep fail-closed tests until that lands.
2. Facility, slot, and layout records for the six-bay demonstration.
3. Bookings with an atomic overlap check, a 15-minute hold, and no-show expiry.
4. Device gateway: three matching readings, contradictory reset, deduplication, and authoritative occupancy.
5. Gate authorization separate from the Flutter animation.
6. Simulated wallet payment, one charge per session, and a receipt.
7. Offline queue and replay.
8. Weekday and hour averages for prediction, labeled as predictions.
9. Google Stitch screens, using the existing widgets and routes.

MongoDB and the Flutter Web administrator portal still need supervisor approval before they are treated as the submission architecture.

## Later

Reports, audit log, and sensor diagnostics. No hardware firmware and no external AI service.
`,
);

add(
  'README.md',
  `# SmartPark

University final-year project: a software-only parking management simulation. One Flutter application covers the driver, administrator, operator, and simulator. One Node.js API is the future authority for parking state.

Phase 1 creates the structure. It does not book slots, take payment, or confirm occupancy.

## Open

- Android Studio: ` + '`apps/smartpark`' + `
- API: ` + '`backend`' + `

## Local API URLs

| Client | Base URL |
| --- | --- |
| Android emulator | http://10.0.2.2:5000 |
| Flutter web and Windows | http://localhost:5000 |

Override with ` + '`--dart-define=API_BASE_URL=...`' + `. Debug and profile Android builds allow cleartext only for ` + '`10.0.2.2`' + `, ` + '`localhost`' + `, and ` + '`127.0.0.1`' + `. Release does not.

## Scripts

See [documentation/setup/local_development.md](documentation/setup/local_development.md). ` + '`scripts/seed_database.ps1`' + ` does not write data.

## Decisions waiting for a supervisor

- MongoDB as the database.
- Flutter Web as the administrator and operator portal, from the same codebase as the driver app.
`,
);

const docs = {
  'documentation/requirements/project_scope.md': `# Project scope

SmartPark demonstrates the parking lifecycle in software: registration, discovery, reservation, a digital ticket, virtual entry, occupancy, billing, a simulated wallet payment, exit, a receipt, and history.

In scope for the whole project: driver, administrator, and operator experiences, a 2D digital twin, analytics, notifications, virtual sensor diagnostics, and offline event sync.

Out of scope: Arduino, ESP32, physical sensors, RFID, servos, real card payments, Firebase, and external AI APIs.

Phase 1 delivers the repository structure only.
`,
  'documentation/requirements/functional_requirements.md': `# Functional requirements

These are targets. Phase 1 does not satisfy them.

- Register a driver and a vehicle.
- Show facilities and slot availability.
- Reserve a slot without overlapping another active reservation.
- Hold a reservation for 15 minutes after the scheduled arrival, then expire a no-show.
- Issue a single-use ticket code.
- Authorize virtual entry and exit on the server.
- Confirm occupancy only after three consecutive matching readings. A contradictory reading resets the sequence.
- Keep reservation status, physical occupancy, and sensor health separate. A failed sensor does not mark an occupied bay available.
- Bill from entry and exit timestamps, with an hourly rate and a peak multiplier, in integer minor units.
- Pay only from a simulated wallet, once per session, and issue a receipt.
- Queue simulator events while offline and replay them without duplicates. New bookings and payments stay unavailable offline.
- Predict occupancy from weekday and hour averages, and label it as a prediction.
`,
  'documentation/requirements/non_functional_requirements.md': `# Non-functional requirements

- Run the demonstration on a Windows laptop.
- Reflect an accepted sensor change within about two seconds under normal demonstration conditions. This is not measured yet.
- Fail closed when authentication is absent.
- Keep developer tools out of release builds.
- Use UTC for stored event times.
- Avoid floating-point money.
`,
  'documentation/requirements/assumptions_constraints.md': `# Assumptions and constraints

- No physical hardware is available or required.
- MongoDB on localhost is the proposed store and needs supervisor approval.
- Flutter Web for administration needs supervisor approval. The driver app remains the same Flutter project.
- Demonstration accounts in database/fixtures are fictional and local.
- Google Stitch designs arrive later and should replace placeholder screens without moving domain rules into widgets.
`,
  'documentation/architecture/system_architecture.md': `# System architecture

Proposed shape:

1. The Flutter app renders driver, admin, operator, and simulator screens.
2. The simulator emits virtual events. It does not confirm occupancy.
3. The Node device gateway will validate, deduplicate, and debounce those events.
4. Express modules will own bookings, sessions, gates, billing, and payments.
5. Socket.io will later publish facility-scoped events to authenticated clients.

Phase 1 wires the processes and the contracts. The gateway returns 501 for a valid event. Jobs do not run.

## Supervisor approval

MongoDB and the Flutter Web admin portal are proposals, not approved submission decisions.
`,
  'documentation/architecture/flutter_architecture.md': `# Flutter architecture

The app is ` + '`apps/smartpark`' + `.

- ` + '`lib/app`' + ` boots Riverpod and GoRouter.
- ` + '`lib/core`' + ` holds theme, network, storage, and guards.
- ` + '`lib/shared`' + ` holds widgets and shells.
- ` + '`lib/features/<name>`' + ` uses presentation, domain, and data. Splash and onboarding are presentation-only.
- ` + '`main.dart`' + `, ` + '`main_dev.dart`' + `, and ` + '`main_demo.dart`' + ` select the environment.
- Web and Windows do not import ` + '`dart:io`' + ` SQLite. Storage is chosen with a conditional export.

Release builds redirect guarded routes to login because no session exists. Debug builds allow the screen gallery so screens can be previewed. That switch is not authorization.
`,
  'documentation/architecture/backend_architecture.md': `# Backend architecture

` + '`backend`' + ` is one Express process, ES modules.

- ` + '`src/modules`' + ` is one folder per business area. Routes other than public auth use ` + '`authenticate`' + ` and ` + '`authorize`' + `, and both deny the request.
- Public auth handlers return 501.
- ` + '`src/gateway`' + ` validates the event envelope and does not apply it.
- ` + '`src/simulator`' + ` can describe scenarios. Routes are behind the same deny middleware. The clock can advance in unit tests and does not change parking state.
- ` + '`src/jobs`' + ` lists disabled jobs. ` + '`startJobs`' + ` throws if any job is enabled.
- ` + '`src/realtime`' + ` rejects sockets.

Do not add a success response for an operation that is not implemented.
`,
  'documentation/architecture/deployment_architecture.md': `# Deployment

The intended demonstration is local:

- API on port 5000.
- Flutter on an Android emulator, Chrome, or Windows.
- MongoDB on 127.0.0.1:27017 when a supervisor approves it.

There is no Kubernetes cluster, no hosted payment provider, and no production secret in the repository. ` + '`JWT_SECRET`' + ` in ` + '`.env.example`' + ` is empty.
`,
  'documentation/simulation/simulation_architecture.md': `# Simulation architecture

The Flutter module ` + '`features/simulation`' + ` owns painters, a canvas, a controllable clock, and engines. Only the clock has behaviour. The other engines throw.

The Node gateway is the future authority. A second engine must not mark a bay occupied because the animation arrived there.

Default layout codes: A-01, A-02, A-03, A-04, B-01, B-02, plus one entry gate and one exit gate. EV, accessible, and VIP bays are represented in the slot type enum for later layouts.
`,
  'documentation/simulation/simulation_rules.md': `# Simulation rules

These rules are specified for a later phase. They are not enforced yet.

## Occupancy

- A bay is physically empty or occupied.
- Reservation status is stored separately.
- Sensor health is stored separately.
- A sensor failure does not mark an occupied bay available.
- Three consecutive matching readings confirm a new occupancy state.
- A contradictory reading resets that sequence.
- The device gateway accepts confirmed changes. The app should then reflect them within about two seconds in a normal demo.

## Bookings

- No overlapping reservation for the same slot.
- Fifteen-minute arrival hold.
- No-show reservations expire.
- A cancelled booking does not become active without a new or restored reservation.
- A completed booking cannot be cancelled.

## Gates

- Opening requires backend authorization.
- QR or manual codes are validated.
- A ticket cannot be reused.
- Entry and exit are idempotent.
- Only operators and administrators can use simulation controls.
- Authorization and the gate animation are separate.

## Offline

- Queue events with unique ids, timestamps, and sequence numbers.
- Replay them when the connection returns.
- Ignore duplicates.
- Do not create bookings or payments while disconnected.
- Keep local simulation state apart from confirmed state.

## Billing

- Charge from authoritative entry and exit timestamps.
- Hourly rate and a configurable peak multiplier.
- Simulated wallet only.
- One receipt, and no second charge for the same session.

## Prediction

- Average historical occupancy by weekday and hour.
- No machine-learning model.
- Predicted availability is not confirmed availability.
`,
  'documentation/simulation/event_lifecycle.md': `# Event lifecycle

Proposed sequence:

1. The Flutter simulator creates an envelope: eventId, eventType, source, facilityId, deviceId, timestamp, sequence, schemaVersion, payload.
2. If the device is offline, the envelope is stored locally.
3. On reconnect, envelopes are submitted in sequence order.
4. The gateway checks the shape, then later checks duplicates, debounce, and authorization.
5. Only an accepted result changes confirmed occupancy, gate state, or a session.
6. Socket.io later notifies authenticated clients in the facility room.

Phase 1 stops at step 4's shape check and responds 501. Nothing is stored.
`,
  'documentation/simulation/simulation_scenarios.md': `# Scenarios

Registered, not executable:

normal parking, vehicle entry, vehicle exit, walk-in, full capacity, booking conflict, no-show, overstay, invalid ticket, false reading, noisy sensor, offline sensor, stuck sensor, delayed heartbeat, offline connection, event replay, duplicate event, payment failure.

` + '`runScenario`' + ` throws. The Flutter scenario classes are placeholders.
`,
  'documentation/simulation/offline_sync.md': `# Offline sync

Not implemented.

The future queue keeps event id, timestamp, and sequence. Replay must be idempotent. Bookings and payments are refused while disconnected. Local animation state is not treated as the server state.
`,
  'documentation/simulation/hardware_replacement.md': `# Hardware replacement

There is no Arduino, ESP32, infrared sensor, RFID reader, or servo in this project. Each physical device is a virtual device:

- Occupancy sensor: a boolean reading plus health.
- Gate: an authorization result and a separate animation.
- Status LED: a color derived from slot status.
- Availability display: a count derived from confirmed empty bays.

The Flutter painters draw these. They do not talk to serial ports.
`,
  'documentation/database/database_schema.md': `# Database schema

See [../../database/README.md](../../database/README.md). The schema pages there match the proposed collections. Mongoose files under ` + '`backend/src/modules`' + ` are scaffolds and are not evidence that the database exists.
`,
  'documentation/database/entity_relationships.md': `# Entity relationships

See [../../database/erd/README.md](../../database/erd/README.md). Relationships are proposed. Cardinality is not enforced.
`,
  'documentation/api/api_endpoints.md': `# API endpoints

Implemented:

- ` + '`GET /health`' + ` and ` + '`GET /api/health`' + ` return 200. ` + '`database`' + ` is ` + '`not-connected`' + ` even if a later process happens to reach MongoDB, because the health payload does not inspect a live client. Treat it as process liveness only.

Not implemented, public, HTTP 501:

- ` + '`POST /api/auth/register`' + `
- ` + '`POST /api/auth/login`' + `
- ` + '`POST /api/auth/forgot-password`' + `
- ` + '`POST /api/auth/verify-otp`' + `
- ` + '`POST /api/auth/reset-password`' + `

Fail closed, HTTP 401:

- Every other ` + '`/api/*`' + ` module route, including simulator start and pause.

Gateway:

- ` + '`POST /api/gateway/events`' + ` returns 400 for a bad envelope and 501 for a valid one. Parking state does not change.

The OpenAPI file is [../../contracts/api/openapi.yaml](../../contracts/api/openapi.yaml). It is a skeleton, not a complete contract.
`,
  'documentation/api/realtime_events.md': `# Realtime events

See [../../contracts/events/socket-events.md](../../contracts/events/socket-events.md). Connections are rejected until socket authentication exists.
`,
  'documentation/diagrams/use_case_diagram.md': `# Use case diagram

Proposed outline, not a finalized UML export.

Actors: driver, operator, administrator, virtual sensor.

Driver use cases: find parking, reserve, show ticket, pay from wallet, view history.
Operator use cases: verify ticket, open a virtual gate, register a walk-in, watch alerts.
Administrator use cases: manage the facility, pricing, users, and reports.
`,
  'documentation/diagrams/activity_diagram.md': `# Activity diagram

Proposed reservation path: choose bay, submit booking, server checks overlap, hold for 15 minutes, expire or check in. The check is not implemented, so this diagram is a target.
`,
  'documentation/diagrams/class_diagram.md': `# Class diagram

Flutter features follow entity, repository, and use case types. The simulation package adds engines and events. Backend modules follow model, repository, service, controller, and routes. Several of those classes only throw or return 501.
`,
  'documentation/diagrams/sequence_diagram.md': `# Sequence diagram

Proposed entry sequence: app presents ticket, API authorizes, simulator plays the gate animation, sensor readings reach the gateway, three matches confirm occupancy, the session starts. Phase 1 has no such call chain.
`,
  'documentation/diagrams/state_transition_diagram.md': `# State transitions

Proposed booking states: pending, confirmed, cancelled, expired, completed. Completed does not return to cancelled. Cancelled does not become active without a new reservation.

Slot commercial status, occupancy, and sensor health transition independently.
`,
  'documentation/diagrams/dfd_level_0.md': `# DFD level 0

Proposed context: drivers, operators, and administrators exchange bookings and payments with SmartPark. Virtual devices send events. The system returns availability, tickets, and receipts. This is not a measured data flow.
`,
  'documentation/diagrams/dfd_level_1.md': `# DFD level 1

Proposed processes: accounts, catalog, reservations, gateway, sessions, billing, notifications. The gateway is the only process that should accept sensor events.
`,
  'documentation/diagrams/dfd_level_2.md': `# DFD level 2

Proposed gateway detail: validate envelope, drop duplicates, debounce readings, then update occupancy. Only the envelope check exists. It does not write.
`,
  'documentation/ui/design_system.md': `# Design system

Light: primary #172B3A, accent #147D78, background #F5F7FA, surface #FFFFFF, secondary text #64748B, border #E2E8F0, available #239B63, reserved #D99A28, occupied #D94C4C, offline #94A3B8, special #7868B0.

Dark: background #101820, surface #182630, elevated #20313D, text #F1F5F9, secondary #A8B8C5, border #334653, accent #45B8AB.

Material 3. Card radius 16, button 12, input 10. Inter is the intended typeface; the app uses the platform font until font files are added. Do not register missing asset files.
`,
  'documentation/ui/screen_mapping.md': `# Screen mapping

[SCREEN_INVENTORY.md](../../SCREEN_INVENTORY.md) maps each class to a file and, where one exists, a route. Google Stitch exports belong in ` + '`design/google_stitch`' + ` and should be implemented inside the existing screen file.
`,
  'documentation/ui/navigation_flow.md': `# Navigation

Public routes start at splash, onboarding, and auth. ` + '`/`' + ` redirects to ` + '`/splash`' + `.

Driver, administrator, and operator routes use shell widgets. Admin simulation routes live in the simulation route list and are mounted on the admin shell.

` + '`/dev/gallery`' + ` exists only outside release builds. Parameterized previews use the demo ids in ` + '`scripts/scaffold/catalog.mjs`' + `.
`,
  'documentation/testing/test_plan.md': `# Test plan

Run now:

- ` + '`flutter test`' + ` for the clock, validators, currency format, the create-booking throw, and placeholder widgets.
- ` + '`npm test`' + ` for health, the 501 login, the 401 booking list, the gateway envelope, the disabled jobs, and the Node clock.

Skipped on purpose until the behaviour exists:

booking conflicts, back-to-back reservations, the 15-minute no-show, three matching readings, contradictory reset, heartbeat failure, stuck sensor, gate authorization, invalid ticket, duplicate events, queue persistence, offline replay, simulated payment, duplicate payment, role access beyond the current 401, historical averages, and the full lifecycle.

Do not replace a skipped test with one that passes without asserting that behaviour.
`,
  'documentation/testing/acceptance_criteria.md': `# Acceptance criteria

A later phase is acceptable when:

- Overlapping bookings are rejected by an atomic server write.
- A no-show expires after 15 minutes.
- Occupancy flips only after three matching readings and resets on a contradiction.
- A dead sensor does not free an occupied bay.
- An invalid or reused ticket does not open a gate.
- The same event id and the same payment are applied once.
- Offline events replay in order.
- Prediction is an average and is labeled as a prediction.
- Release builds hide the screen gallery and still deny unauthenticated API calls.

None of these criteria pass in Phase 1.
`,
  'documentation/setup/windows_setup.md': `# Windows setup

Installed on the development machine used for this scaffold: Flutter stable, Dart, Node.js, npm, and Git. Confirm with ` + '`scripts/check_environment.ps1`' + `.

If Flutter is missing, install the SDK from https://docs.flutter.dev/get-started/install/windows and add it to the user PATH. Do not install it globally from this repository.

If Node.js is missing, install the current LTS or current release from https://nodejs.org. The scaffold was generated with Node 26.

MongoDB Community Server is optional until a supervisor approves it. The API listens without it.
`,
  'documentation/setup/android_studio_setup.md': `# Android Studio

Open ` + '`apps/smartpark`' + ` as the Flutter project. Use an Android emulator for the driver UI and Chrome for the web shell.

Android SDK licenses are an environment concern. This repository does not run ` + '`flutter doctor --android-licenses`' + ` or change system SDKs.

Internet permission is on the main manifest. Cleartext HTTP to the local API is limited to debug and profile network security configs.
`,
  'documentation/setup/local_development.md': `# Local development

From ` + '`SmartPark-FYP`' + `:

| Script | What it does now |
| --- | --- |
| check_environment.ps1 | Prints Flutter, Dart, Node, npm, and Git versions. Operational. |
| install_dependencies.ps1 | ` + '`flutter pub get`' + ` and ` + '`npm install`' + `. Operational when those tools exist. |
| setup.ps1 | Runs the two scripts above. Operational. |
| run_backend.ps1 | Starts the API. Operational after npm install. It does not require MongoDB. |
| run_driver.ps1 | ` + '`flutter run`' + ` for ` + '`main_dev.dart`' + `. Pass ` + '`-Device`' + `. Operational when a device is running. |
| run_admin.ps1 | Same app on Chrome. Operational when Chrome is available. |
| run_demo.ps1 | ` + '`main_demo.dart`' + ` on Chrome. Operational when Chrome is available. |
| analyze_flutter.ps1 | ` + '`flutter analyze`' + `. Operational. |
| run_tests.ps1 | Flutter and backend tests. Operational after dependencies are installed. |
| seed_database.ps1 | Refuses to write. It is not a seeder. |
| clean_build.ps1 | ` + '`flutter clean`' + ` only. It does not delete source files. |

API configuration comes from ` + '`--dart-define=API_BASE_URL`' + ` or the platform default in ` + '`lib/core/config`' + `.
`,
  'design/README.md': `# Design handoff

Google Stitch exports go in:

- ` + '`design/google_stitch/driver`' + `
- ` + '`design/google_stitch/admin`' + `
- ` + '`design/google_stitch/operator`' + `
- ` + '`design/google_stitch/simulator`' + `
- ` + '`design/google_stitch/components`' + `

Tokens and notes go in ` + '`design/design_tokens`' + `. Reference captures go in ` + '`design/screen_references`' + `. Files waiting to be copied into ` + '`apps/smartpark/assets`' + ` go in ` + '`design/assets_to_import`' + `.

## Mapping

Find the screen in [SCREEN_INVENTORY.md](../SCREEN_INVENTORY.md). Edit that Dart file. Keep the widget class name. Do not move booking rules, money, or sensor rules into the widget.

## Shared widgets

Prefer ` + '`lib/shared/widgets`' + ` for buttons, fields, cards, and shells. Add a shared widget when a second screen needs the same control.

## Visual rules

Use the colors, radii, and spacing in ` + '`lib/core/theme`' + `. Add Inter font files before changing ` + '`pubspec.yaml`' + `. Until then the platform font stays.

## HTML exports

A Stitch HTML export is a reference. Rebuild it with Flutter widgets (` + '`Row`' + `, ` + '`Column`' + `, ` + '`CustomPainter`' + `). Do not embed a web page as the screen.
`,
  'demo/README.md': `# Demo

Place later demonstration scripts and captured walkthrough notes here. Phase 1 does not include a scripted scenario run.
`,
  'screenshots/README.md': `# Screenshots

Place report screenshots here after the UI exists. No stock images are shipped in the app assets.
`,
  'backend/README.md': `# SmartPark API

Phase 1 Express scaffold.

\`\`\`powershell
cd backend
npm install
npm test
npm start
\`\`\`

` + '`GET http://localhost:5000/health`' + ` returns 200. Copy ` + '`.env.example`' + ` to ` + '`.env`' + ` locally if you want a different port. Do not commit ` + '`.env`' + `. Leave ` + '`JWT_SECRET`' + ` empty until authentication is implemented; the process still starts and still denies protected routes.

MongoDB is optional. A refused connection is logged and the port still opens.

Protected routes return 401. Public auth routes return 501. ` + '`POST /api/gateway/events`' + ` returns 400 or 501 and does not change parking state.
`,
  'postman/SmartPark.postman_collection.json': JSON.stringify(
    {
      info: {
        name: 'SmartPark Phase 1',
        schema: 'https://schema.getpostman.com/json/collection/v2.1.0/collection.json',
      },
      item: [
        {
          name: 'Health',
          request: { method: 'GET', url: 'http://localhost:5000/health' },
          event: [],
        },
        {
          name: 'Login is not implemented',
          request: {
            method: 'POST',
            header: [{ key: 'Content-Type', value: 'application/json' }],
            body: { mode: 'raw', raw: '{"email":"driver.local@smartpark.test","password":"local-demo-only-not-a-real-password"}' },
            url: 'http://localhost:5000/api/auth/login',
          },
        },
        {
          name: 'Bookings are denied',
          request: { method: 'GET', url: 'http://localhost:5000/api/bookings' },
        },
      ],
    },
    null,
    2,
  ),
  '.github/workflows/ci.yml': `name: CI

on:
  workflow_dispatch:

jobs:
  flutter:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: apps/smartpark
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with:
          channel: stable
      - run: flutter pub get
      - run: flutter analyze
      - run: flutter test

  backend:
    runs-on: ubuntu-latest
    defaults:
      run:
        working-directory: backend
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: 22
      - run: npm install
      - run: npm test
`,
};

for (const [path, contents] of Object.entries(docs)) {
  add(path, contents);
}

const rules = {
  'project-architecture.mdc': `---
description: SmartPark feature boundaries and authority of the backend
alwaysApply: true
---

# Project architecture

- Keep feature-first clean architecture. Presentation, domain, and data stay apart.
- Use one Flutter project for driver, administrator, operator, and simulator.
- Put routes in the GoRouter tables and API URLs in the config objects.
- The backend is the authority for bookings, occupancy, payments, and gate authorization.
- The Flutter simulator proposes events. It does not confirm parking state.
- Do not add microservices, hardware SDKs, Firebase, or an external AI API.
- Do not delete existing files unless the user asks.
`,
  'flutter-standards.mdc': `---
description: Dart and Flutter conventions for SmartPark
globs: apps/smartpark/**/*.dart
alwaysApply: false
---

# Flutter standards

- snake_case files and directories. PascalCase classes.
- Reuse shared widgets instead of copying a control into a feature.
- Do not import dart:io or sqflite from web-safe libraries. Use the storage factory.
- Do not register asset paths that have no file.
- Keep the screen gallery behind the release conditional export.
- Run dart format and flutter analyze after meaningful Dart edits.
`,
  'backend-standards.mdc': `---
description: Express module conventions and fail-closed defaults
globs: backend/**/*.js
alwaysApply: false
---

# Backend standards

- Use ES modules.
- One module folder owns its model, repository, service, controller, routes, validation, and constants.
- Unimplemented operations return HTTP 501 with success false.
- Authentication and authorization stay fail-closed until they are actually implemented.
- Do not schedule a job that is still a placeholder.
- Do not log secrets.
`,
  'simulation-standards.mdc': `---
description: Virtual device rules for the simulator and gateway
globs: "{apps/smartpark/lib/features/simulation/**/*.dart,backend/src/gateway/**/*.js,backend/src/simulator/**/*.js}"
alwaysApply: false
---

# Simulation standards

- No physical hardware and no game engine.
- Reservation status, occupancy, and sensor health are separate.
- Three matching readings will confirm occupancy later. Do not skip that rule.
- A sensor fault must not free an occupied bay.
- Gate animation waits for backend authorization.
- Offline events keep ids, timestamps, and sequence numbers.
- Time in tests comes from SimulationClock, not the wall clock.
`,
  'ui-design-system.mdc': `---
description: SmartPark visual tokens until Stitch screens arrive
globs: apps/smartpark/lib/**/*.dart
alwaysApply: false
---

# UI design system

- Material 3, with the tokens in lib/core/theme.
- Light primary #172B3A and accent #147D78. Status colors stay available, reserved, occupied, offline, and special.
- Radii are 16 for cards, 12 for buttons, and 10 for inputs.
- Use the platform font until Inter files exist.
- Do not replace a placeholder screen with a final layout unless a file in design/google_stitch is the reference.
- Map a design onto the existing screen class. Do not invent a second screen.
`,
  'security-standards.mdc': `---
description: Fail-closed auth, local secrets, and simulated payments
alwaysApply: true
---

# Security

- No hardcoded secrets. JWT_SECRET stays empty in the example env file.
- Do not commit a .env file.
- Protected routes deny access when auth is not implemented.
- The screen gallery and the preview role switch are not authorization.
- Payments are simulated wallet entries only.
- Socket rooms, when they exist, must be authenticated and facility-specific.
- Debug cleartext is limited to the local API hosts. Do not enable it for release.
`,
  'testing-standards.mdc': `---
description: How to add tests without pretending unfinished work passes
globs: "{apps/smartpark/test/**/*.dart,apps/smartpark/integration_test/**/*.dart,backend/tests/**/*.js}"
alwaysApply: false
---

# Testing

- Test behaviour that exists. Skip a future rule with an explicit TODO.
- Do not write a test that passes by expecting true.
- Keep monetary assertions in minor units.
- Drive the simulation clock from the test.
- Run flutter analyze and the relevant test command after a behaviour change.
`,
  'implementation-workflow.mdc': `---
description: Order of work for SmartPark phases
alwaysApply: true
---

# Implementation workflow

- Preserve existing files. Inspect before replacing an implementation.
- Implement one module at a time, behind the current fail-closed checks.
- Update IMPLEMENTATION_STATUS.md when a behaviour becomes real.
- Run static analysis after meaningful changes.
- Ask before adding a package, a database, or a hosted service.
- Final UI waits for the design reference.
`,
};

for (const [name, contents] of Object.entries(rules)) {
  add(`.cursor/rules/${name}`, contents);
}

const ps1 = {
  'scripts/check_environment.ps1': `\$ErrorActionPreference = 'Stop'
\$tools = @(
  @{ Name = 'flutter'; Args = @('--version') },
  @{ Name = 'dart'; Args = @('--version') },
  @{ Name = 'node'; Args = @('--version') },
  @{ Name = 'npm'; Args = @('--version') },
  @{ Name = 'git'; Args = @('--version') }
)
\$failed = \$false
foreach (\$tool in \$tools) {
  \$command = Get-Command \$tool.Name -ErrorAction SilentlyContinue
  if (-not \$command) {
    Write-Host "MISSING: \$(\$tool.Name)"
    \$failed = \$true
    continue
  }
  Write-Host "FOUND: \$(\$command.Source)"
  & \$tool.Name @(\$tool.Args)
  if (\$LASTEXITCODE -ne 0) { \$failed = \$true }
}
if (\$failed) { exit 1 }
`,
  'scripts/install_dependencies.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Push-Location (Join-Path \$Root 'apps/smartpark')
try { flutter pub get; if (\$LASTEXITCODE -ne 0) { exit \$LASTEXITCODE } }
finally { Pop-Location }
Push-Location (Join-Path \$Root 'backend')
try { npm install; if (\$LASTEXITCODE -ne 0) { exit \$LASTEXITCODE } }
finally { Pop-Location }
`,
  'scripts/setup.ps1': `\$ErrorActionPreference = 'Stop'
& (Join-Path \$PSScriptRoot 'check_environment.ps1')
if (\$LASTEXITCODE -ne 0) { exit \$LASTEXITCODE }
& (Join-Path \$PSScriptRoot 'install_dependencies.ps1')
exit \$LASTEXITCODE
`,
  'scripts/run_backend.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Set-Location (Join-Path \$Root 'backend')
if (-not (Test-Path 'node_modules')) {
  Write-Host 'backend/node_modules is missing. Run scripts/install_dependencies.ps1 first.'
  exit 1
}
npm start
`,
  'scripts/run_driver.ps1': `param([string] \$Device)
\$ErrorActionPreference = 'Stop'
if (-not \$Device) {
  Write-Host 'Pass -Device with an id from flutter devices. Example: .\\scripts\\run_driver.ps1 -Device emulator-5554'
  exit 1
}
\$Root = Split-Path -Parent \$PSScriptRoot
Set-Location (Join-Path \$Root 'apps/smartpark')
flutter run -d \$Device -t lib/main_dev.dart
`,
  'scripts/run_admin.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Set-Location (Join-Path \$Root 'apps/smartpark')
flutter run -d chrome -t lib/main_dev.dart --dart-define=API_BASE_URL=http://localhost:5000
`,
  'scripts/run_demo.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Set-Location (Join-Path \$Root 'apps/smartpark')
flutter run -d chrome -t lib/main_demo.dart --dart-define=API_BASE_URL=http://localhost:5000
`,
  'scripts/seed_database.ps1': `\$ErrorActionPreference = 'Stop'
Write-Host 'Seeding is not implemented in Phase 1.'
Write-Host 'This script does not connect to MongoDB and does not insert fixtures.'
exit 2
`,
  'scripts/run_tests.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Push-Location (Join-Path \$Root 'apps/smartpark')
try { flutter test; if (\$LASTEXITCODE -ne 0) { exit \$LASTEXITCODE } }
finally { Pop-Location }
Push-Location (Join-Path \$Root 'backend')
try { npm test; exit \$LASTEXITCODE }
finally { Pop-Location }
`,
  'scripts/analyze_flutter.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Set-Location (Join-Path \$Root 'apps/smartpark')
flutter analyze
exit \$LASTEXITCODE
`,
  'scripts/clean_build.ps1': `\$ErrorActionPreference = 'Stop'
\$Root = Split-Path -Parent \$PSScriptRoot
Set-Location (Join-Path \$Root 'apps/smartpark')
flutter clean
exit \$LASTEXITCODE
`,
};

for (const [path, contents] of Object.entries(ps1)) {
  add(path, contents.replaceAll('\\$', '$').replaceAll('\\`', '`'));
}

for (const dir of [
  'design/google_stitch/driver',
  'design/google_stitch/admin',
  'design/google_stitch/operator',
  'design/google_stitch/simulator',
  'design/google_stitch/components',
  'design/design_tokens',
  'design/screen_references',
  'design/assets_to_import',
]) {
  add(`${dir}/.gitkeep`, '');
}

add(
  'scripts/check_backend_syntax.mjs',
  `import { readdirSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';

const backend = join(import.meta.dirname, '..', 'backend');
const files = [];
function walk(dir) {
  for (const name of readdirSync(dir)) {
    if (name === 'node_modules') continue;
    const full = join(dir, name);
    if (statSync(full).isDirectory()) walk(full);
    else if (name.endsWith('.js')) files.push(full);
  }
}
walk(join(backend, 'src'));
walk(join(backend, 'tests'));
let failed = 0;
for (const file of files) {
  const result = spawnSync(process.execPath, ['--check', file], { stdio: 'inherit' });
  if (result.status !== 0) failed += 1;
}
if (failed > 0) {
  console.error(failed + ' files failed syntax check.');
  process.exit(1);
}
console.log('Syntax check passed for ' + files.length + ' files.');
`,
);

for (const [relativePath, contents] of files) {
  const target = join(root, relativePath);
  mkdirSync(dirname(target), { recursive: true });
  writeFileSync(target, contents, 'utf8');
}

console.log('Wrote ' + files.size + ' documentation and tooling files.');
console.log(JSON.stringify({ ...counts, features: features.length, backendModules: backendModules.length, engines: engines.length, events: events.length }, null, 2));
