import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Brand colours used by the SmartPark mark.
abstract final class MarkColors {
  static const navy = Color(0xFF021625);
  static const deepTeal = Color(0xFF0E4A55);
  static const teal = Color(0xFF147D78);
  static const mint = Color(0xFF9EEBD7);
}

/// The SmartPark mark: a map pin holding a "P", with sensor waves.
///
/// [progress] runs from 0 to 1 and builds the mark piece by piece (pin, then
/// letter, then waves) so the splash can animate it. Use 1 for a still mark.
class SmartParkMarkPainter extends CustomPainter {
  const SmartParkMarkPainter({
    this.background = true,
    this.contentScale = 1,
    this.progress = 1,
    this.cornerRadius = 0.23,
  });

  /// Paints the rounded gradient tile behind the pin.
  final bool background;

  /// Shrinks the pin and waves around the centre (adaptive-icon safe zone).
  final double contentScale;
  final double progress;

  /// Tile corner radius as a fraction of the side; 0 gives a full-bleed square.
  final double cornerRadius;

  static double _seg(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);
    if (background) {
      paintBackground(canvas, s, cornerRadius: cornerRadius);
    }
    canvas.translate(s / 2, s / 2);
    canvas.scale(contentScale);
    canvas.translate(-s / 2, -s / 2);
    _paintPin(canvas, s);
    canvas.restore();
  }

  static void paintBackground(
    Canvas canvas,
    double s, {
    double cornerRadius = 0.23,
  }) {
    final tile = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, s, s),
      Radius.circular(s * cornerRadius),
    );
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [MarkColors.deepTeal, MarkColors.navy],
        ).createShader(Rect.fromLTWH(0, 0, s, s)),
    );
    canvas.save();
    canvas.clipRRect(tile);
    canvas.drawCircle(
      Offset(s * 0.22, s * 0.18),
      s * 0.62,
      Paint()
        ..shader = RadialGradient(
          colors: [
            MarkColors.mint.withValues(alpha: 0.22),
            MarkColors.mint.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(s * 0.22, s * 0.18), radius: s * 0.62),
        ),
    );
    canvas.restore();
  }

  void _paintPin(Canvas canvas, double s) {
    final pinIn = Curves.easeOutBack.transform(_seg(progress, 0, 0.45));
    final letterIn = Curves.easeOut.transform(_seg(progress, 0.3, 0.65));
    final center = Offset(s * 0.47, s * 0.45);
    final radius = s * 0.215;
    final tip = Offset(s * 0.47, s * 0.835);

    // Ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(tip.dx, tip.dy + s * 0.015),
        width: s * 0.26 * pinIn,
        height: s * 0.05 * pinIn,
      ),
      Paint()..color = MarkColors.mint.withValues(alpha: 0.28),
    );

    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.scale(pinIn.clamp(0.0, 1.2));
    canvas.translate(-tip.dx, -tip.dy);

    final pin = _pinPath(center, radius, tip);
    canvas.drawShadow(pin, Colors.black, s * 0.02, false);
    canvas.drawPath(
      pin,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [MarkColors.mint, Color(0xFF3FB7A6), MarkColors.teal],
          stops: [0, 0.55, 1],
        ).createShader(Rect.fromPoints(center - Offset(radius, radius), tip)),
    );
    // Soft highlight on the pin head.
    canvas.drawCircle(
      center - Offset(radius * 0.35, radius * 0.4),
      radius * 0.45,
      Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 0),
          ],
        ).createShader(
          Rect.fromCircle(
            center: center - Offset(radius * 0.35, radius * 0.4),
            radius: radius * 0.45,
          ),
        ),
    );

    // The "P".
    if (letterIn > 0) {
      final stroke = s * 0.068;
      final left = center.dx - s * 0.058;
      final top = center.dy - s * 0.112;
      final bottom = center.dy + s * 0.125;
      final bowlBottom = center.dy + s * 0.035;
      final bowlRadius = (bowlBottom - top) / 2;
      final bowlX = center.dx + s * 0.022;
      final letter = Path()
        ..moveTo(left, bottom)
        ..lineTo(left, top)
        ..lineTo(bowlX, top)
        ..arcToPoint(
          Offset(bowlX, bowlBottom),
          radius: Radius.circular(bowlRadius),
        )
        ..lineTo(left, bowlBottom);
      final metric = letter.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * letterIn),
        Paint()
          ..color = MarkColors.navy
          ..style = PaintingStyle.stroke
          ..strokeWidth = stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.restore();

    // Sensor waves, lit one after the other.
    final waveCenter = Offset(s * 0.665, s * 0.265);
    for (var i = 0; i < 2; i++) {
      final t = Curves.easeOut.transform(_seg(progress, 0.55 + i * 0.15, 0.85 + i * 0.15));
      if (t <= 0) continue;
      final r = s * (0.105 + i * 0.075);
      canvas.drawArc(
        Rect.fromCircle(center: waveCenter, radius: r),
        -math.pi * 0.5 + math.pi * 0.06,
        math.pi * 0.38 * t,
        false,
        Paint()
          ..color = MarkColors.mint.withValues(alpha: (i == 0 ? 1 : 0.7) * t)
          ..style = PaintingStyle.stroke
          ..strokeWidth = s * 0.042
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  static Path _pinPath(Offset c, double r, Offset tip) {
    final d = tip.dy - c.dy;
    // Angle where the tangent lines from the tip meet the circle.
    final a = math.acos(r / d);
    final start = math.pi / 2 + a; // left tangent point (y down)
    final left = c + Offset(math.cos(start) * r, math.sin(start) * r);
    return Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(left.dx, left.dy)
      ..arcTo(
        Rect.fromCircle(center: c, radius: r),
        start,
        2 * math.pi - 2 * a,
        false,
      )
      ..close();
  }

  @override
  bool shouldRepaint(SmartParkMarkPainter old) =>
      old.progress != progress ||
      old.background != background ||
      old.contentScale != contentScale ||
      old.cornerRadius != cornerRadius;
}

/// The SmartPark mark as a widget.
class SmartParkMark extends StatelessWidget {
  const SmartParkMark({
    this.size = 40,
    this.background = true,
    this.progress = 1,
    super.key,
  });

  final double size;
  final bool background;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'SmartPark',
      image: true,
      child: SizedBox.square(
        dimension: size,
        child: CustomPaint(
          painter: SmartParkMarkPainter(
            background: background,
            progress: progress,
          ),
        ),
      ),
    );
  }
}
