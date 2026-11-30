# Android Studio

Open `apps/smartpark` as the Flutter project. Use an Android emulator for the driver UI and Chrome for the web shell.

Android SDK licenses are an environment concern. This repository does not run `flutter doctor --android-licenses` or change system SDKs.

Internet permission is on the main manifest. Cleartext HTTP to the local API is limited to debug and profile network security configs.
