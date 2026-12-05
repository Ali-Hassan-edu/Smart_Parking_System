// Renders the SmartPark mark into the Android and web icon files.
//
// Run from apps/smartpark:  flutter test tool/generate_brand_icons.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_mark.dart';

Future<void> _render(
  String path,
  int size,
  void Function(Canvas canvas, double size) paint,
) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  paint(canvas, size.toDouble());
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File(path);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
}

void _mark(Canvas canvas, double size, SmartParkMarkPainter painter) =>
    painter.paint(canvas, Size.square(size));

void main() {
  testWidgets('render brand icons', (tester) async {
    await tester.runAsync(() async {
      const res = 'android/app/src/main/res';
      const legacy = {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      };
      for (final entry in legacy.entries) {
        await _render(
          '$res/mipmap-${entry.key}/ic_launcher.png',
          entry.value,
          (c, s) => _mark(c, s, const SmartParkMarkPainter(contentScale: 0.92)),
        );
      }
      // Adaptive icon layers (108dp at xxxhdpi); content kept inside the safe zone.
      await _render(
        '$res/drawable-nodpi/smartpark_mark.png',
        432,
        (c, s) => _mark(
          c,
          s,
          const SmartParkMarkPainter(background: false, contentScale: 0.62),
        ),
      );
      await _render(
        '$res/drawable-nodpi/smartpark_icon_background.png',
        432,
        (c, s) => SmartParkMarkPainter.paintBackground(c, s, cornerRadius: 0),
      );

      const web = 'web';
      await _render(
        '$web/favicon.png',
        32,
        (c, s) => _mark(c, s, const SmartParkMarkPainter(contentScale: 1.05)),
      );
      for (final size in [192, 512]) {
        await _render(
          '$web/icons/Icon-$size.png',
          size,
          (c, s) => _mark(c, s, const SmartParkMarkPainter(contentScale: 0.92)),
        );
        await _render(
          '$web/icons/Icon-maskable-$size.png',
          size,
          (c, s) => _mark(
            c,
            s,
            const SmartParkMarkPainter(cornerRadius: 0, contentScale: 0.7),
          ),
        );
      }
    });
  });
}
