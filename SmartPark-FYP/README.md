# SmartPark

University final-year project: a software-only parking management simulation. One Flutter application covers the driver, administrator, operator, and simulator. One Node.js API is the future authority for parking state.

Phase 1 creates the structure. It does not book slots, take payment, or confirm occupancy.

## Open

- Android Studio: `apps/smartpark`
- API: `backend`

## Local API URLs

| Client | Base URL |
| --- | --- |
| Android emulator | http://10.0.2.2:5000 |
| Flutter web and Windows | http://localhost:5000 |

Override with `--dart-define=API_BASE_URL=...`. Debug and profile Android builds allow cleartext only for `10.0.2.2`, `localhost`, and `127.0.0.1`. Release does not.

## Scripts

See [documentation/setup/local_development.md](documentation/setup/local_development.md). `scripts/seed_database.ps1` does not write data.

## Decisions waiting for a supervisor

- MongoDB as the database.
- Flutter Web as the administrator and operator portal, from the same codebase as the driver app.
