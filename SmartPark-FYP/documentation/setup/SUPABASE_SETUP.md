# Supabase setup

The Flutter app reads two compile-time values:

- `SUPABASE_URL`
- `SUPABASE_PUBLISHABLE_KEY`

Copy `apps/smartpark/dart_defines.example.json` to `apps/smartpark/dart_defines.json` and fill in the publishable key for project `azuztpwamqcefczggxpf`. That JSON file is gitignored. Do not put a service role key in it.

From `apps/smartpark`:

```powershell
flutter run -d chrome -t lib/main_dev.dart --dart-define-from-file=dart_defines.json
```

If the defines are missing, the app still starts and leaves Supabase closed. Existing screens still call the legacy Node API until each feature is switched over.

The live project URL is `https://azuztpwamqcefczggxpf.supabase.co`. A publishable-key request returned SmartPark Central and slots A-01, A-02, A-03, A-04, B-01, and B-02.
