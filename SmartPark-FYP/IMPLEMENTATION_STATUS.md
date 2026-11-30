# Implementation status

Phase 2 code is in the existing Flutter and Node modules. The database-backed foundation tests passed against an in-memory standalone MongoDB 8.2.6 instance after the Visual C++ runtime was installed.

| Area | Status |
| --- | --- |
| Flutter application shell, theme, routing | Kept. Listed screens now call the API |
| Screen gallery | Still development-only and outside the session guard |
| Login, registration, driver home, facilities, live map, vehicles, bookings, QR ticket, admin dashboard, slot management, simulator | Functional forms and lists. Final Stitch layouts are not applied |
| Other screens | Placeholders |
| Authentication | JWT, bcrypt cost 12, driver-only public registration, blocked accounts rejected |
| Facility and slot API | Reads require a signed-in user. Writes require an administrator |
| Vehicles | Owner-only create, update, delete, and default selection |
| Bookings | Atomic interval update on the slot document. 15-minute hold. Cancel and no-show job are coded |
| Tickets | Opaque token. QR renders that token |
| Device gateway | Operator or administrator token, three-reading debounce, duplicate and unknown-sensor rejection |
| Socket.io | JWT handshake and `facility:{id}` rooms. The foundation test received `slot.updated` within two seconds |
| Simulator | Canvas and controls send events. They do not write occupancy directly |
| Background jobs | Only booking expiry can be scheduled. The other six stay disabled |
| MongoDB | Standalone. Models and seed exist. No local `mongod` was installed |
| Payments, prediction, billing, offline replay, gate automation | Not implemented |

Validation results are recorded at the bottom of this file after the commands in section 35 of the brief have been run. Do not treat a row above as a passed product test.

## Validation

Recorded from commands that actually ran on this machine. A skipped test is not a pass of the business rule.

| Check | Result |
| --- | --- |
| `flutter pub get` | Passed on 27 Nov 2026. |
| `flutter analyze` | Passed after the Phase 2 screens. No issues. |
| `dart format` | Applied to `apps/smartpark/lib` and `apps/smartpark/test` on 27 Nov 2026. |
| `flutter test` | Passed. 16 tests passed and 7 future tests skipped. |
| `flutter build web --debug` | Passed. Output: `apps/smartpark/build/web`. Wasm dry-run still warns about `image` and `socket_io_common`. The JavaScript build succeeded. |
| `flutter build apk --debug` | Passed after the Phase 2 screens, in about 33 seconds. Output: `apps/smartpark/build/app/outputs/flutter-apk/app-debug.apk`. It was not installed because no emulator was connected. |
| `npm test` excluding `foundations.test.js` | Passed. 11 tests passed and 17 placeholder tests skipped. |
| `tests/integration/foundations.test.js` | Passed. 13 tests, including concurrent bookings, sensor debounce, and a facility-room update received inside two seconds. |
| `npm run lint` | Passed. ESLint reported no problems. |
| `GET /health` | Not rechecked after Phase 2. Disconnected Mongoose is reported as `database: not-connected` and `authentication: jwt`. |

## Android build diagnosis

The first `assembleDebug` was not failing a compile. Non-verbose Flutter prints only `Running Gradle task 'assembleDebug'...` while Gradle downloads dependencies.

Verbose output showed the long step: `:app:checkDebugDuplicateClasses` downloading the Flutter engine debug JAR from `storage.googleapis.com/download.flutter.io`. One ABI artifact is about 103 MB. The default debug APK requests three ABIs (`armeabi-v7a`, `arm64-v8a`, `x86_64`). A direct download of that host ran at roughly 30 KB/s, so the transfer alone can take most of an hour and looks idle.

A second problem made that worse. `android/gradle.properties` asked for an 8 GB heap and a 4 GB metaspace ceiling. This machine has 16 GB of RAM and about 4 GB free. The first daemon stayed near 120 MB and then stopped using CPU. The heap is now 2 GB, metaspace 512 MB, and the Kotlin daemon 1 GB. Gradle 8.14, Android Gradle Plugin 8.11.1, and Kotlin 2.2.20 were not changed.

`JAVA_HOME` is unset. Flutter and Gradle use Android Studio's JBR 21 (`C:\Program Files\Android\Android Studio\jbr`). The `java` on `PATH` is Temurin 25 and is not the compiler Gradle uses. Android SDK is `C:\Users\premier\AppData\Local\Android\Sdk`, with platforms 33 through 36.1, build-tools 36.1.0, platform-tools, and NDK 28.2.13676358. The app compiles for Java 17, minSdk 24, and compile/target SDK 36.

The only SDK license `sdkmanager` still wanted was the microXR emulator preview license. It is not required to compile this APK. It was accepted so `flutter doctor` would stop flagging the toolchain. No emulator was connected, so the APK was not installed on a device.

Launch from `apps/smartpark` after starting an emulator in Android Studio:

```powershell
flutter devices
flutter run -d <device-id> -t lib/main_dev.dart
```

## Run Phase 2

MongoDB must be a standalone server. Set `JWT_SECRET` before starting the API. Do not commit `.env`.

```powershell
cd backend
copy .env.example .env
# Set JWT_SECRET in .env. Leave it empty in the example file.
npm start
npm run seed
```

From `apps/smartpark`:

```powershell
flutter run -d chrome -t lib/main_dev.dart
```

Local demonstration accounts are created by the seed. The password is the local-only value in `backend/src/seeds/demo_accounts.js`. Public registration creates drivers only.

`npm audit` reported moderate advisories in Jest's dependency tree. They were not changed.

Counts for the generated tree are in [PROJECT_STRUCTURE.md](PROJECT_STRUCTURE.md). The 193 Flutter screen files include the 192 catalog screens plus the development-only gallery screen.
