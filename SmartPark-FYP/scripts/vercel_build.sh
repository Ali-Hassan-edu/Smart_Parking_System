#!/usr/bin/env bash
# Builds the SmartPark web portal on Vercel.
# Needs SUPABASE_URL and SUPABASE_PUBLISHABLE_KEY set as Vercel environment variables.
set -euo pipefail

FLUTTER_VERSION="${FLUTTER_VERSION:-3.41.9}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

for name in SUPABASE_URL SUPABASE_PUBLISHABLE_KEY; do
  if [ -z "${!name:-}" ]; then
    echo "Missing $name. Add it in Vercel: Project > Settings > Environment Variables." >&2
    exit 1
  fi
done

if ! command -v flutter >/dev/null 2>&1; then
  FLUTTER_HOME="$ROOT/.flutter-sdk"
  if [ ! -x "$FLUTTER_HOME/bin/flutter" ]; then
    echo "Installing Flutter $FLUTTER_VERSION"
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_HOME"
  fi
  export PATH="$FLUTTER_HOME/bin:$PATH"
fi

flutter --version
flutter config --no-analytics >/dev/null

cd "$ROOT/apps/smartpark"
flutter pub get
flutter build web --release \
  --dart-define=SUPABASE_URL="$SUPABASE_URL" \
  --dart-define=SUPABASE_PUBLISHABLE_KEY="$SUPABASE_PUBLISHABLE_KEY"
