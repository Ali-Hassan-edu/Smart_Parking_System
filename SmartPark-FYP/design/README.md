# Design handoff

Google Stitch exports go in:

- `design/google_stitch/driver`
- `design/google_stitch/admin`
- `design/google_stitch/operator`
- `design/google_stitch/simulator`
- `design/google_stitch/components`

Tokens and notes go in `design/design_tokens`. Reference captures go in `design/screen_references`. Files waiting to be copied into `apps/smartpark/assets` go in `design/assets_to_import`.

## Mapping

Find the screen in [SCREEN_INVENTORY.md](../SCREEN_INVENTORY.md). Edit that Dart file. Keep the widget class name. Do not move booking rules, money, or sensor rules into the widget.

## Shared widgets

Prefer `lib/shared/widgets` for buttons, fields, cards, and shells. Add a shared widget when a second screen needs the same control.

## Visual rules

Use the colors, radii, and spacing in `lib/core/theme`. Add Inter font files before changing `pubspec.yaml`. Until then the platform font stays.

## HTML exports

A Stitch HTML export is a reference. Rebuild it with Flutter widgets (`Row`, `Column`, `CustomPainter`). Do not embed a web page as the screen.
