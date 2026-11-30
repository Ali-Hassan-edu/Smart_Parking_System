# Project structure

Counts below exclude `node_modules`, `.dart_tool`, `build`, `.git`, and `_archive`.

| Item | Count |
| --- | ---: |
| Folders | 940 |
| Dart files | 996 |
| JavaScript files | 286 |
| Flutter screen files | 193 |
| Driver screens | 86 |
| Administrator screens | 79 |
| Operator screens | 12 |
| Simulator screens | 15 |
| Feature modules | 35 |
| Backend modules | 28 |
| Simulation engine files | 11 |
| Simulation event files | 11 |

Feature modules: admin_dashboard, alerts, analytics, authentication, billing, bookings, device_health, dev_tools, driver_dashboard, facilities, floors, gate_control, guidance, history, layout_editor, notifications, onboarding, operator_dashboard, parking, payments, prediction, profile, receipts, reports, roles, sessions, settings, simulation, splash, support, tickets, users, vehicles, wallet, zones.

Backend modules: alerts, analytics, audit, auth, billing, bookings, diagnostics, facilities, floors, gates, history, layouts, notifications, payments, predictions, pricing, receipts, reports, roles, sensors, sessions, settings, slots, tickets, users, vehicles, wallets, zones.

Open the Flutter application from `apps/smartpark`. Open the API from `backend`.

```text
.cursor/
  rules/
.editorconfig
.github/
  workflows/
.gitignore
DEVELOPMENT_ROADMAP.md
IMPLEMENTATION_STATUS.md
PROJECT_STRUCTURE.md
README.md
SCREEN_INVENTORY.md
apps/
  smartpark/
backend/
  .env.example
  .gitignore
  README.md
  eslint.config.js
  jest.config.js
  package.json
  src/
  tests/
contracts/
  api/
  events/
  models/
database/
  README.md
  erd/
  fixtures/
  indexes/
  migrations/
  schemas/
  seeds/
demo/
  README.md
design/
  README.md
  assets_to_import/
  design_tokens/
  google_stitch/
  screen_references/
documentation/
  api/
  architecture/
  database/
  diagrams/
  requirements/
  setup/
  simulation/
  testing/
  ui/
postman/
  SmartPark.postman_collection.json
screenshots/
  README.md
scripts/
  analyze_flutter.ps1
  check_backend_syntax.mjs
  check_environment.ps1
  clean_build.ps1
  install_dependencies.ps1
  run_admin.ps1
  run_backend.ps1
  run_demo.ps1
  run_driver.ps1
  run_tests.ps1
  scaffold/
  seed_database.ps1
  setup.ps1
```
