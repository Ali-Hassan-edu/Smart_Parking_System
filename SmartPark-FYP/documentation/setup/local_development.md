# Local development

From `SmartPark-FYP`:

| Script | What it does now |
| --- | --- |
| check_environment.ps1 | Prints Flutter, Dart, Node, npm, and Git versions. Operational. |
| install_dependencies.ps1 | `flutter pub get` and `npm install`. Operational when those tools exist. |
| setup.ps1 | Runs the two scripts above. Operational. |
| run_backend.ps1 | Starts the API. Operational after npm install. It does not require MongoDB. |
| run_driver.ps1 | `flutter run` for `main_dev.dart`. Pass `-Device`. Operational when a device is running. |
| run_admin.ps1 | Same app on Chrome. Operational when Chrome is available. |
| run_demo.ps1 | `main_demo.dart` on Chrome. Operational when Chrome is available. |
| analyze_flutter.ps1 | `flutter analyze`. Operational. |
| run_tests.ps1 | Flutter and backend tests. Operational after dependencies are installed. |
| seed_database.ps1 | Refuses to write. It is not a seeder. |
| clean_build.ps1 | `flutter clean` only. It does not delete source files. |

API configuration comes from `--dart-define=API_BASE_URL` or the platform default in `lib/core/config`.
