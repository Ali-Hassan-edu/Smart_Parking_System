import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Vector car drawings shared by the splash and onboarding scenes.
abstract final class VehicleArt {
  /// Body colours used for traffic, picked by a stable index per vehicle.
  static const palette = [
    Color(0xFF14A38B),
    Color(0xFFF2F4F7),
    Color(0xFF3B82F6),
    Color(0xFF94A3B8),
    Color(0xFF8B5CF6),
    Color(0xFF38BDF8),
    Color(0xFF475569),
  ];
  static Color colorFor(Object key) =>
      palette[(key.hashCode & 0x7fffffff) % palette.length];

  /// Draws a top-view vehicle centred on [at] whose nose points along [angle]
  /// (0 = east), [length] long and [breadth] wide.
  static void topAt(
    Canvas canvas,
    Offset at,
    double angle, {
    required double length,
    required double breadth,
    required Color body,
    bool bike = false,
  }) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle + math.pi / 2);
    final rect = Rect.fromCenter(center: Offset.zero, width: breadth, height: length);
    if (bike) {
      motorbike(canvas, rect, body: body);
    } else {
      top(canvas, rect, body: body);
    }
    canvas.restore();
  }

  /// A motorbike with rider seen from above, nose up, filling [rect] (about 1:2.4).
  static void motorbike(Canvas canvas, Rect rect, {required Color body}) {
    final w = rect.width;
    final h = rect.height;
    Offset p(double x, double y) => rect.topLeft + Offset(x * w, y * h);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.shift(Offset(w * 0.1, h * 0.03)), Radius.circular(w * 0.5)),
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );
    final tyre = Paint()..color = const Color(0xFF0B1118);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.3, 0.0), p(0.7, 0.24)), Radius.circular(w * 0.2)), tyre);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.3, 0.76), p(0.7, 1.0)), Radius.circular(w * 0.2)), tyre);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromPoints(p(0.2, 0.18), p(0.8, 0.82)), Radius.circular(w * 0.3)),
      Paint()..color = body,
    );
    canvas.drawLine(
      p(-0.05, 0.26),
      p(1.05, 0.26),
      Paint()
        ..color = const Color(0xFF2B3742)
        ..strokeWidth = math.max(1, h * 0.04)
        ..strokeCap = StrokeCap.round,
    );
    // Rider's shoulders and helmet.
    canvas.drawOval(Rect.fromPoints(p(0.05, 0.42), p(0.95, 0.66)), Paint()..color = const Color(0xFF1F2937));
    canvas.drawCircle(p(0.5, 0.46), w * 0.28, Paint()..color = Color.lerp(body, Colors.white, 0.35)!);
    canvas.drawCircle(p(0.5, 0.1), w * 0.1, Paint()..color = const Color(0xFFFFF4C4));
  }

  /// A car seen from the side, facing right, filling [rect] (about 2.5:1).
  static void side(
    Canvas canvas,
    Rect rect, {
    required Color body,
    bool headlights = false,
    double wheelTurn = 0,
  }) {
    final w = rect.width;
    final h = rect.height;
    Offset p(double x, double y) => rect.topLeft + Offset(x * w, y * h);

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(center: p(0.5, 0.97), width: w * 1.02, height: h * 0.12),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );

    if (headlights) {
      final beam = Path()
        ..moveTo(p(0.97, 0.52).dx, p(0.97, 0.52).dy)
        ..lineTo(p(1.75, 0.38).dx, p(1.75, 0.38).dy)
        ..lineTo(p(1.75, 0.98).dx, p(1.75, 0.98).dy)
        ..close();
      canvas.drawPath(
        beam,
        Paint()
          ..shader = LinearGradient(
            colors: [
              const Color(0xFFFFF2B0).withValues(alpha: 0.45),
              const Color(0xFFFFF2B0).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromPoints(p(0.97, 0.38), p(1.75, 0.98))),
      );
    }

    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color.lerp(body, Colors.white, 0.28)!, body, Color.lerp(body, Colors.black, 0.35)!],
        stops: const [0, 0.5, 1],
      ).createShader(rect);

    final cabin = Path()
      ..moveTo(p(0.17, 0.5).dx, p(0.17, 0.5).dy)
      ..lineTo(p(0.29, 0.17).dx, p(0.29, 0.17).dy)
      ..quadraticBezierTo(p(0.32, 0.07).dx, p(0.31, 0.07).dy, p(0.42, 0.07).dx, p(0.42, 0.07).dy)
      ..lineTo(p(0.63, 0.07).dx, p(0.63, 0.07).dy)
      ..quadraticBezierTo(p(0.7, 0.07).dx, p(0.7, 0.07).dy, p(0.75, 0.17).dx, p(0.75, 0.17).dy)
      ..lineTo(p(0.86, 0.46).dx, p(0.86, 0.46).dy)
      ..close();
    final lower = RRect.fromRectAndCorners(
      Rect.fromPoints(p(0.0, 0.42), p(1.0, 0.84)),
      topLeft: Radius.circular(h * 0.16),
      topRight: Radius.circular(h * 0.3),
      bottomLeft: Radius.circular(h * 0.1),
      bottomRight: Radius.circular(h * 0.12),
    );
    canvas.drawPath(cabin, paint);
    canvas.drawRRect(lower, paint);

    // Windows.
    final glass = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFB9E6F2), Color(0xFF2A4B5E)],
      ).createShader(Rect.fromPoints(p(0.25, 0.12), p(0.8, 0.46)));
    canvas.drawPath(
      Path()
        ..moveTo(p(0.25, 0.46).dx, p(0.25, 0.46).dy)
        ..lineTo(p(0.33, 0.2).dx, p(0.33, 0.2).dy)
        ..quadraticBezierTo(p(0.35, 0.14).dx, p(0.35, 0.14).dy, p(0.41, 0.14).dx, p(0.41, 0.14).dy)
        ..lineTo(p(0.5, 0.14).dx, p(0.5, 0.14).dy)
        ..lineTo(p(0.5, 0.46).dx, p(0.5, 0.46).dy)
        ..close(),
      glass,
    );
    canvas.drawPath(
      Path()
        ..moveTo(p(0.53, 0.46).dx, p(0.53, 0.46).dy)
        ..lineTo(p(0.53, 0.14).dx, p(0.53, 0.14).dy)
        ..lineTo(p(0.63, 0.14).dx, p(0.63, 0.14).dy)
        ..quadraticBezierTo(p(0.67, 0.14).dx, p(0.67, 0.14).dy, p(0.7, 0.21).dx, p(0.7, 0.21).dy)
        ..lineTo(p(0.78, 0.46).dx, p(0.78, 0.46).dy)
        ..close(),
      glass,
    );

    final line = Paint()
      ..color = Colors.black.withValues(alpha: 0.25)
      ..strokeWidth = math.max(1, h * 0.02)
      ..style = PaintingStyle.stroke;
    canvas.drawLine(p(0.515, 0.47), p(0.515, 0.8), line);
    canvas.drawLine(p(0.04, 0.58), p(0.96, 0.58), line..color = Colors.white.withValues(alpha: 0.18));
    // Door handles.
    final handle = Paint()..color = Colors.black.withValues(alpha: 0.35);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.42, 0.52), p(0.47, 0.55)), Radius.circular(h * 0.02)), handle);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.64, 0.52), p(0.69, 0.55)), Radius.circular(h * 0.02)), handle);

    // Lights.
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromPoints(p(0.93, 0.47), p(0.995, 0.56)), Radius.circular(h * 0.04)),
      Paint()..color = const Color(0xFFFFF4C4),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromPoints(p(0.0, 0.47), p(0.045, 0.57)), Radius.circular(h * 0.03)),
      Paint()..color = const Color(0xFFE5484D),
    );

    for (final x in [0.21, 0.79]) {
      wheel(canvas, p(x, 0.82), h * 0.19, turn: wheelTurn);
    }
  }

  static void wheel(Canvas canvas, Offset c, double r, {double turn = 0}) {
    canvas.drawCircle(c, r, Paint()..color = const Color(0xFF0B1118));
    canvas.drawCircle(c, r * 0.62, Paint()..color = const Color(0xFFB8C4CE));
    canvas.drawCircle(c, r * 0.5, Paint()..color = const Color(0xFF5B6B78));
    final spoke = Paint()
      ..color = const Color(0xFFDDE5EB)
      ..strokeWidth = r * 0.13
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 5; i++) {
      final a = turn + i * 2 * math.pi / 5;
      canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * r * 0.5, spoke);
    }
    canvas.drawCircle(c, r * 0.14, Paint()..color = const Color(0xFF2B3742));
  }

  /// A car seen from above, nose up, filling [rect] (about 1:2.1).
  static void top(Canvas canvas, Rect rect, {required Color body}) {
    final w = rect.width;
    final h = rect.height;
    Offset p(double x, double y) => rect.topLeft + Offset(x * w, y * h);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect.shift(Offset(w * 0.06, h * 0.03)), Radius.circular(w * 0.34)),
      Paint()..color = Colors.black.withValues(alpha: 0.35),
    );
    // Mirrors.
    final mirror = Paint()..color = Color.lerp(body, Colors.black, 0.25)!;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(-0.1, 0.3), p(0.06, 0.35)), Radius.circular(w * 0.04)), mirror);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.94, 0.3), p(1.1, 0.35)), Radius.circular(w * 0.04)), mirror);

    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(w * 0.34)),
      Paint()
        ..shader = LinearGradient(
          colors: [Color.lerp(body, Colors.black, 0.25)!, Color.lerp(body, Colors.white, 0.22)!, Color.lerp(body, Colors.black, 0.25)!],
        ).createShader(rect),
    );
    final glass = Paint()..color = const Color(0xFF1B3242);
    canvas.drawPath(
      Path()
        ..moveTo(p(0.12, 0.38).dx, p(0.12, 0.38).dy)
        ..quadraticBezierTo(p(0.5, 0.2).dx, p(0.5, 0.2).dy, p(0.88, 0.38).dx, p(0.88, 0.38).dy)
        ..lineTo(p(0.8, 0.45).dx, p(0.8, 0.45).dy)
        ..lineTo(p(0.2, 0.45).dx, p(0.2, 0.45).dy)
        ..close(),
      glass,
    );
    canvas.drawPath(
      Path()
        ..moveTo(p(0.18, 0.8).dx, p(0.18, 0.8).dy)
        ..lineTo(p(0.82, 0.8).dx, p(0.82, 0.8).dy)
        ..quadraticBezierTo(p(0.5, 0.9).dx, p(0.5, 0.9).dy, p(0.18, 0.8).dx, p(0.18, 0.8).dy)
        ..close(),
      glass,
    );
    canvas.drawPath(
      Path()
        ..moveTo(p(0.2, 0.73).dx, p(0.2, 0.73).dy)
        ..lineTo(p(0.8, 0.73).dx, p(0.8, 0.73).dy)
        ..lineTo(p(0.84, 0.79).dx, p(0.84, 0.79).dy)
        ..lineTo(p(0.16, 0.79).dx, p(0.16, 0.79).dy)
        ..close(),
      glass,
    );
    // Roof sheen.
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromPoints(p(0.22, 0.47), p(0.78, 0.71)), Radius.circular(w * 0.12)),
      Paint()..color = Colors.white.withValues(alpha: 0.1),
    );
    final light = Paint()..color = const Color(0xFFFFF4C4);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.1, 0.02), p(0.3, 0.06)), Radius.circular(w * 0.04)), light);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.7, 0.02), p(0.9, 0.06)), Radius.circular(w * 0.04)), light);
    final tail = Paint()..color = const Color(0xFFE5484D);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.1, 0.955), p(0.28, 0.985)), Radius.circular(w * 0.03)), tail);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromPoints(p(0.72, 0.955), p(0.9, 0.985)), Radius.circular(w * 0.03)), tail);
  }
}
