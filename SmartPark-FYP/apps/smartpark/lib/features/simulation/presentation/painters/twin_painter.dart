import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';

class TwinBay {
  const TwinBay({
    required this.code,
    required this.rect,
    required this.occupied,
    required this.reserved,
    this.bike = false,
  });

  final String code;
  final Rect rect;
  final bool occupied;
  final bool reserved;
  final bool bike;
}

class FleetMark {
  const FleetMark({required this.at, this.bike = false});

  final Offset at;
  final bool bike;
}

class TwinPainter extends CustomPainter {
  const TwinPainter({
    required this.bays,
    required this.vehicle,
    required this.rotation,
    required this.showVehicle,
    required this.entryOpen,
    required this.exitOpen,
    required this.route,
    this.pulse = 0,
    this.roll = 0,
    this.showSensors = false,
    this.vehicleIsBike = false,
    this.fleet = const [],
  });

  final List<TwinBay> bays;
  final Offset vehicle;
  final double rotation;
  final bool showVehicle;
  final double entryOpen;
  final double exitOpen;
  final List<Offset> route;
  final double pulse;
  final double roll;
  final bool showSensors;
  final bool vehicleIsBike;
  final List<FleetMark> fleet;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 520, size.height / 280);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 520, 280),
        const Radius.circular(16),
      ),
      Paint()..color = AppColors.primary,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(16, 124, 488, 36),
        const Radius.circular(8),
      ),
      Paint()..color = AppColors.primaryContainer,
    );
    if (route.length > 1) {
      final path = Path()..moveTo(route.first.dx, route.first.dy);
      for (final point in route.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.secondaryContainer
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    for (final bay in bays) {
      final color = bay.occupied
          ? AppColors.occupied
          : bay.reserved
          ? AppColors.reserved
          : AppColors.available;
      canvas.drawRRect(
        RRect.fromRectAndRadius(bay.rect, const Radius.circular(8)),
        Paint()..color = color.withValues(alpha: 0.28),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(bay.rect, const Radius.circular(8)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      final label = bay.occupied ? 'Occupied' : bay.reserved ? 'Reserved' : 'Free';
      _text(canvas, bay.code, bay.rect.center - const Offset(0, 7));
      _text(canvas, label, bay.rect.center + const Offset(0, 8), size: 8, color: color);
      if (!bay.occupied && !bay.reserved) {
        canvas.drawCircle(
          bay.rect.center,
          16 + pulse * 6,
          Paint()
            ..color = color.withValues(alpha: 0.18 * (1 - pulse))
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      }
    }
    if (showSensors) {
      for (final point in const [Offset(36, 142), Offset(96, 142), Offset(400, 142), Offset(470, 142)]) {
        canvas.drawCircle(point, 5, Paint()..color = AppColors.accent.withValues(alpha: 0.35));
        canvas.drawCircle(point, 2.5, Paint()..color = AppColors.accent);
      }
    }
    _gate(canvas, const Offset(78, 124), entryOpen);
    _gate(canvas, const Offset(442, 124), exitOpen);
    _text(canvas, 'ENTRY', const Offset(40, 112));
    _text(canvas, 'EXIT', const Offset(470, 112));
    for (final mark in fleet) {
      _vehicle(canvas, mark.at, 0, mark.bike, roll);
    }
    if (showVehicle) {
      _vehicle(canvas, vehicle, rotation, vehicleIsBike, roll);
    }
    canvas.restore();
  }

  void _vehicle(Canvas canvas, Offset at, double angle, bool bike, double roll) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        bike ? const Rect.fromLTWH(-8, -16, 16, 32) : const Rect.fromLTWH(-22, -9, 44, 18),
        const Radius.circular(6),
      ),
      Paint()..color = AppColors.secondaryContainer,
    );
    if (!bike) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-6, -6, 16, 12), const Radius.circular(3)),
        Paint()..color = AppColors.primaryContainer,
      );
      for (final wheel in const [Offset(-12, -9), Offset(12, -9), Offset(-12, 9), Offset(12, 9)]) {
        canvas.save();
        canvas.translate(wheel.dx, wheel.dy);
        canvas.rotate(roll * math.pi * 2);
        canvas.drawCircle(Offset.zero, 2.6, Paint()..color = AppColors.onPrimary);
        canvas.drawLine(
          const Offset(-2.2, 0),
          const Offset(2.2, 0),
          Paint()
            ..color = AppColors.primary
            ..strokeWidth = 1.2,
        );
        canvas.restore();
      }
    }
    canvas.drawCircle(const Offset(16, 0), 2, Paint()..color = AppColors.accent);
    canvas.restore();
  }

  void _gate(Canvas canvas, Offset hinge, double openness) {
    canvas.save();
    canvas.translate(hinge.dx, hinge.dy);
    canvas.rotate(-openness.clamp(0, 1) * math.pi / 2);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, 36),
      Paint()
        ..color = openness > 0.85 ? AppColors.available : AppColors.occupied
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  void _text(Canvas canvas, String value, Offset at, {double size = 11, Color color = AppColors.onPrimary}) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w700),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(TwinPainter oldDelegate) => true;
}
