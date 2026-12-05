import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/art/vehicle_art.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_mark.dart';

enum OnboardingScene { city, lot, gate }

/// Full-bleed illustrated background for an onboarding page.
///
/// The picture is drawn in the top [stage] fraction of the screen, where the
/// text panel does not cover it. [t] (0 to 1) drives the entrance animation.
class OnboardingScenePainter extends CustomPainter {
  OnboardingScenePainter(this.scene, this.t, {this.stage = 0.62});

  final OnboardingScene scene;
  final double t;
  final double stage;

  static double seg(double t, double from, double to) =>
      ((t - from) / (to - from)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height * stage);
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF071C29));
    canvas.save();
    canvas.clipRect(Rect.fromLTWH(0, 0, size.width, size.height * (stage + 0.1)));
    switch (scene) {
      case OnboardingScene.city:
        _city(canvas, rect);
      case OnboardingScene.lot:
        _lot(canvas, rect);
      case OnboardingScene.gate:
        _gate(canvas, rect);
    }
    canvas.restore();
  }

  // ── Scene 1: a garage in the city and a car on its way ───────────────────
  void _city(Canvas canvas, Rect r) {
    final w = r.width;
    final h = r.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 1.2),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF041726), Color(0xFF0B3A4C), Color(0xFF1B6E6C)],
          stops: [0, 0.6, 1],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    final random = math.Random(11);
    final star = Paint()..color = Colors.white.withValues(alpha: 0.55);
    for (var i = 0; i < 26; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * w, random.nextDouble() * h * 0.4),
        random.nextDouble() * 1.2 + 0.3,
        star,
      );
    }
    final roadTop = h * 0.8;

    // Skyline.
    var x = -10.0;
    final far = Paint()..color = const Color(0xFF0A2C3E);
    final window = Paint()..color = const Color(0xFFFFE08A).withValues(alpha: 0.5);
    while (x < w) {
      final bw = w * (0.08 + random.nextDouble() * 0.1);
      final bh = h * (0.25 + random.nextDouble() * 0.35);
      final b = Rect.fromLTWH(x, roadTop - bh, bw, bh);
      canvas.drawRect(b, far);
      for (var wy = b.top + 8; wy < b.bottom - 10; wy += 11) {
        for (var wx = b.left + 5; wx < b.right - 6; wx += 9) {
          if (random.nextDouble() < 0.22) {
            canvas.drawRect(Rect.fromLTWH(wx, wy, 4, 5), window);
          }
        }
      }
      x += bw + 4;
    }

    // Parking garage.
    final garage = Rect.fromLTRB(w * 0.42, h * 0.34, w * 0.95, roadTop);
    canvas.drawRect(garage, Paint()..color = const Color(0xFF16394A));
    final floors = 4;
    final floorH = garage.height / floors;
    final colors = [
      const Color(0xFFE5484D),
      const Color(0xFFF2F4F7),
      const Color(0xFF3B82F6),
      const Color(0xFFF5B83D),
      const Color(0xFF94A3B8),
    ];
    for (var f = 0; f < floors; f++) {
      final top = garage.top + f * floorH;
      final opening = Rect.fromLTRB(garage.left + 8, top + floorH * 0.22, garage.right - 8, top + floorH - 4);
      canvas.drawRect(opening, Paint()..color = const Color(0xFF0B2230));
      canvas.drawRect(
        Rect.fromLTRB(opening.left, opening.top, opening.right, opening.top + 2),
        Paint()..color = const Color(0xFF9EEBD7).withValues(alpha: 0.5),
      );
      final carW = opening.height * 1.9;
      var cx = opening.left + 6 + (f.isEven ? 0 : carW * 0.5);
      var n = f;
      while (cx + carW < opening.right - 4) {
        if ((n + f) % 3 != 1) {
          VehicleArt.side(
            canvas,
            Rect.fromLTWH(cx, opening.bottom - carW * 0.4, carW, carW * 0.4),
            body: colors[n % colors.length],
          );
        }
        cx += carW + 6;
        n++;
      }
      canvas.drawRect(
        Rect.fromLTRB(garage.left, top + floorH - 4, garage.right, top + floorH),
        Paint()..color = const Color(0xFF2A5566),
      );
    }

    // Glowing "P" sign on the garage.
    final signIn = Curves.easeOutBack.transform(seg(t, 0.15, 0.5));
    final sign = Rect.fromCenter(center: Offset(garage.left + 26, garage.top - 4), width: 38, height: 38);
    canvas.save();
    canvas.translate(sign.center.dx, sign.center.dy);
    canvas.scale(signIn);
    canvas.translate(-sign.center.dx, -sign.center.dy);
    canvas.drawCircle(sign.center, 34, Paint()..color = const Color(0xFF9EEBD7).withValues(alpha: 0.18));
    canvas.drawRRect(RRect.fromRectAndRadius(sign, const Radius.circular(9)), Paint()..color = const Color(0xFF9EEBD7));
    _letterP(canvas, sign.center, 18, const Color(0xFF021625));
    canvas.restore();

    // Road.
    canvas.drawRect(
      Rect.fromLTRB(0, roadTop, w, h * 1.2),
      Paint()..color = const Color(0xFF0B1A24),
    );
    final dash = Paint()..color = Colors.white.withValues(alpha: 0.5);
    final shift = -t * 120;
    for (var dx = shift % 60 - 60; dx < w; dx += 60) {
      canvas.drawRect(Rect.fromLTWH(dx, roadTop + h * 0.11, 30, 3), dash);
    }

    // The driver's car arriving.
    final drive = Curves.easeOutCubic.transform(seg(t, 0, 0.7));
    final carW = w * 0.42;
    final carX = lerpDouble(-carW, w * 0.06, drive)!;
    VehicleArt.side(
      canvas,
      Rect.fromLTWH(carX, roadTop + h * 0.15 - carW * 0.4, carW, carW * 0.4),
      body: const Color(0xFF14A38B),
      headlights: true,
      wheelTurn: drive * 14,
    );

    // A map pin dropping on the garage.
    final pin = seg(t, 0.45, 0.9);
    if (pin > 0) {
      final bounce = Curves.bounceOut.transform(pin);
      final size = w * 0.2;
      final target = Offset(garage.center.dx + 10, garage.top - size * 0.5);
      canvas.save();
      canvas.translate(target.dx - size / 2, lerpDouble(-size, target.dy - size / 2, bounce)!);
      const SmartParkMarkPainter(background: false).paint(canvas, Size.square(size));
      canvas.restore();
    }
  }

  // ── Scene 2: a car pulling into its reserved bay ─────────────────────────
  void _lot(Canvas canvas, Rect r) {
    final w = r.width;
    final h = r.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 1.2),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF15303D), Color(0xFF0E2430)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    final bays = 5;
    final bayW = w / bays;
    final bayH = bayW * 1.75;
    final rowTop = h * 0.1;
    final laneY = rowTop + bayH + bayW * 0.75;
    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.7)
      ..strokeWidth = 3;
    for (var i = 0; i <= bays; i++) {
      canvas.drawLine(Offset(i * bayW, rowTop), Offset(i * bayW, rowTop + bayH), line);
    }
    canvas.drawLine(Offset(0, rowTop), Offset(w, rowTop), line);
    // Lane arrows.
    final arrow = Paint()..color = Colors.white.withValues(alpha: 0.25);
    for (var i = 0; i < 3; i++) {
      final c = Offset(w * (0.2 + i * 0.3), laneY);
      canvas.drawPath(
        Path()
          ..moveTo(c.dx + 12, c.dy - 8)
          ..lineTo(c.dx - 6, c.dy - 8)
          ..lineTo(c.dx - 6, c.dy - 14)
          ..lineTo(c.dx - 18, c.dy)
          ..lineTo(c.dx - 6, c.dy + 14)
          ..lineTo(c.dx - 6, c.dy + 8)
          ..lineTo(c.dx + 12, c.dy + 8)
          ..close(),
        arrow,
      );
    }
    // Second row (lower) partially visible.
    final row2 = laneY + bayW * 0.75;
    for (var i = 0; i <= bays; i++) {
      canvas.drawLine(Offset(i * bayW, row2), Offset(i * bayW, row2 + bayH), line);
    }

    const target = 2;
    final colors = [
      const Color(0xFFE5484D),
      const Color(0xFFF2F4F7),
      const Color(0xFF3B82F6),
      const Color(0xFF64748B),
      const Color(0xFFF5B83D),
    ];
    Rect carIn(int i, double top) => Rect.fromCenter(
      center: Offset(i * bayW + bayW / 2, top + bayH / 2),
      width: bayW * 0.62,
      height: bayH * 0.8,
    );
    for (var i = 0; i < bays; i++) {
      if (i != target) {
        VehicleArt.top(canvas, carIn(i, rowTop), body: colors[i]);
      }
      if (i != 1 && i != 3) {
        VehicleArt.top(canvas, carIn(i, row2), body: colors[(i + 2) % colors.length]);
      }
    }

    // Reserved bay glow.
    final glow = seg(t, 0.1, 0.4);
    final bay = Rect.fromLTWH(target * bayW + 4, rowTop + 4, bayW - 8, bayH - 4);
    canvas.drawRRect(
      RRect.fromRectAndRadius(bay, const Radius.circular(8)),
      Paint()..color = const Color(0xFF9EEBD7).withValues(alpha: 0.18 * glow),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bay, const Radius.circular(8)),
      Paint()
        ..color = const Color(0xFF9EEBD7).withValues(alpha: glow)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // The car follows a curve from the lane into the bay.
    final move = Curves.easeInOutCubic.transform(seg(t, 0.2, 0.95));
    final p0 = Offset(w + bayW, laneY);
    final p1 = Offset(bay.center.dx, laneY);
    final p2 = bay.center + Offset(0, bayH * 0.03);
    Offset at(double s) => p0 * ((1 - s) * (1 - s)) + p1 * (2 * (1 - s) * s) + p2 * (s * s);
    final pos = at(move);
    final ahead = at((move + 0.01).clamp(0, 1));
    final behind = at((move - 0.01).clamp(0, 1));
    final dir = ahead - behind;
    final angle = dir.distance < 0.001 ? 0.0 : math.atan2(dir.dy, dir.dx) + math.pi / 2;
    final carRect = Rect.fromCenter(center: Offset.zero, width: bayW * 0.62, height: bayH * 0.8);
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);
    VehicleArt.top(canvas, carRect, body: const Color(0xFF14A38B));
    canvas.restore();

    // Check badge once parked.
    final done = Curves.easeOutBack.transform(seg(t, 0.85, 1));
    if (done > 0) {
      final c = Offset(bay.right - 4, bay.top + 4);
      canvas.drawCircle(c, 15 * done, Paint()..color = const Color(0xFF239B63));
      final check = Paint()
        ..color = Colors.white
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx - 6 * done, c.dy)
          ..lineTo(c.dx - 1.5 * done, c.dy + 5 * done)
          ..lineTo(c.dx + 7 * done, c.dy - 5 * done),
        check,
      );
    }
  }

  // ── Scene 3: scanning in at the gate ─────────────────────────────────────
  void _gate(Canvas canvas, Rect r) {
    final w = r.width;
    final h = r.height;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 1.2),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0A2A3B), Color(0xFF123F4E)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );
    final ground = h * 0.8;
    // Entrance canopy.
    final canopy = Rect.fromLTRB(w * 0.08, h * 0.16, w * 1.05, h * 0.28);
    canvas.drawRect(canopy, Paint()..color = const Color(0xFF1C4A5A));
    canvas.drawRect(
      Rect.fromLTRB(canopy.left, canopy.bottom - 4, canopy.right, canopy.bottom),
      Paint()..color = const Color(0xFF9EEBD7),
    );
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        Offset(canopy.left + 30 + i * (canopy.width - 40) / 5, canopy.bottom + 6),
        3,
        Paint()..color = const Color(0xFFFFF4C4),
      );
    }
    final sign = Rect.fromCenter(center: Offset(w * 0.2, canopy.center.dy - 2), width: 28, height: 28);
    canvas.drawRRect(RRect.fromRectAndRadius(sign, const Radius.circular(7)), Paint()..color = const Color(0xFF9EEBD7));
    _letterP(canvas, sign.center, 13, const Color(0xFF021625));

    // Dark entrance opening.
    canvas.drawRect(
      Rect.fromLTRB(w * 0.55, canopy.bottom, w * 1.05, ground),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF0B2230), Color(0xFF040F17)],
        ).createShader(Rect.fromLTRB(w * 0.55, canopy.bottom, w, ground)),
    );
    canvas.drawRect(Rect.fromLTRB(0, ground, w, h * 1.2), Paint()..color = const Color(0xFF0B1A24));
    final stripe = Paint()..color = const Color(0xFFF5B83D).withValues(alpha: 0.8);
    for (var i = 0; i < 6; i++) {
      canvas.drawRect(Rect.fromLTWH(w * 0.5 + i * 14, ground + 6, 8, 4), stripe);
    }

    // Ticket pillar with scanner.
    final pillar = Rect.fromLTRB(w * 0.46, ground - h * 0.3, w * 0.53, ground);
    canvas.drawRRect(RRect.fromRectAndRadius(pillar, const Radius.circular(6)), Paint()..color = const Color(0xFFDDE5EB));
    final screen = Rect.fromLTRB(pillar.left + 4, pillar.top + 8, pillar.right - 4, pillar.top + 26);
    final scan = seg(t, 0.4, 0.6);
    canvas.drawRRect(
      RRect.fromRectAndRadius(screen, const Radius.circular(3)),
      Paint()..color = Color.lerp(const Color(0xFF16394A), const Color(0xFF9EEBD7), scan)!,
    );
    final lit = t >= 0.6;
    canvas.drawCircle(
      Offset(pillar.center.dx, pillar.top + 38),
      5,
      Paint()..color = lit ? const Color(0xFF34D399) : const Color(0xFFE5484D),
    );
    if (lit) {
      canvas.drawCircle(
        Offset(pillar.center.dx, pillar.top + 38),
        11,
        Paint()..color = const Color(0xFF34D399).withValues(alpha: 0.3),
      );
    }

    // Barrier arm lifts after the scan.
    final lift = Curves.easeInOutBack.transform(seg(t, 0.6, 0.85));
    final pivot = Offset(pillar.right - 4, pillar.top + 52);
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    canvas.rotate(-lift * math.pi * 0.42);
    final arm = Rect.fromLTWH(0, -4, w * 0.48, 8);
    canvas.drawRRect(RRect.fromRectAndRadius(arm, const Radius.circular(4)), Paint()..color = Colors.white);
    for (var i = 0; i < 5; i++) {
      canvas.drawRect(Rect.fromLTWH(14 + i * arm.width / 5, -4, arm.width / 10, 8), Paint()..color = const Color(0xFFE5484D));
    }
    canvas.restore();
    canvas.drawCircle(pivot, 7, Paint()..color = const Color(0xFF2B3742));

    // Car pulls up to the pillar.
    final drive = Curves.easeOutCubic.transform(seg(t, 0, 0.4));
    final carW = w * 0.42;
    final carX = lerpDouble(-carW, pillar.left - carW * 1.04, drive)!;
    final carTop = ground + h * 0.06 - carW * 0.4;
    VehicleArt.side(
      canvas,
      Rect.fromLTWH(carX, carTop, carW, carW * 0.4),
      body: const Color(0xFF14A38B),
      headlights: true,
      wheelTurn: drive * 12,
    );

    // Digital ticket floating from the car to the scanner.
    final ticket = seg(t, 0.25, 0.55);
    if (ticket > 0 && t < 0.75) {
      final fade = t < 0.6 ? 1.0 : 1 - seg(t, 0.6, 0.75);
      final from = Offset(carX + carW * 0.6, carTop - 10);
      final to = Offset(screen.center.dx, screen.top - 30);
      final c = Offset.lerp(from, to, Curves.easeInOut.transform(ticket))!;
      _qrCard(canvas, c, 46, fade);
    }
  }

  static void _qrCard(Canvas canvas, Offset c, double size, double opacity) {
    final card = Rect.fromCenter(center: c, width: size, height: size);
    canvas.drawRRect(
      RRect.fromRectAndRadius(card.inflate(6), const Radius.circular(10)),
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );
    final cell = size / 7;
    final ink = Paint()..color = const Color(0xFF021625).withValues(alpha: opacity);
    const pattern = [
      '1110111',
      '1010001',
      '1110101',
      '0001010',
      '1110011',
      '1010100',
      '1110111',
    ];
    for (var y = 0; y < 7; y++) {
      for (var x = 0; x < 7; x++) {
        if (pattern[y][x] == '1') {
          canvas.drawRect(Rect.fromLTWH(card.left + x * cell, card.top + y * cell, cell, cell), ink);
        }
      }
    }
  }

  static void _letterP(Canvas canvas, Offset c, double size, Color color) {
    final stroke = size * 0.24;
    final left = c.dx - size * 0.22;
    final top = c.dy - size * 0.38;
    final bottom = c.dy + size * 0.4;
    final bowlBottom = c.dy + size * 0.08;
    final bowlX = c.dx + size * 0.06;
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom)
        ..lineTo(left, top)
        ..lineTo(bowlX, top)
        ..arcToPoint(Offset(bowlX, bowlBottom), radius: Radius.circular((bowlBottom - top) / 2))
        ..lineTo(left, bowlBottom),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(OnboardingScenePainter old) =>
      old.t != t || old.scene != scene || old.stage != stage;
}
