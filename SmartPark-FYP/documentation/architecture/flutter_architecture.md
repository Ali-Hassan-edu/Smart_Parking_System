# Flutter architecture

The app is `apps/smartpark`.

- `lib/app` boots Riverpod and GoRouter.
- `lib/core` holds theme, network, storage, and guards.
- `lib/shared` holds widgets and shells.
- `lib/features/<name>` uses presentation, domain, and data. Splash and onboarding are presentation-only.
- `main.dart`, `main_dev.dart`, and `main_demo.dart` select the environment.
- Web and Windows do not import `dart:io` SQLite. Storage is chosen with a conditional export.

Release builds redirect guarded routes to login because no session exists. Debug builds allow the screen gallery so screens can be previewed. That switch is not authorization.
