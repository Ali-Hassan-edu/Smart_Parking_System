import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';
import 'package:smartpark/shared/widgets/art/vehicle_art.dart';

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
  const FleetMark({required this.at, this.bike = false, this.angle = 0});

  final Offset at;
  final bool bike;
  final double angle;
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
    canvas.scale(size.width / YardDesign.width, size.height / YardDesign.height);
    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(0, 0, YardDesign.width, YardDesign.height),
      const Radius.circular(16),
    );
    // Vehicles that leave through the exit drive out of view instead of over the page.
    canvas.clipRRect(frame);
    canvas.drawRRect(frame, Paint()..color = AppColors.primary);
    for (final lane in const [
      Rect.fromLTWH(16, 192, 928, 36),
      Rect.fromLTWH(28, 84, 904, 28),
      Rect.fromLTWH(28, 306, 904, 28),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(lane, const Radius.circular(8)),
        Paint()..color = AppColors.primaryContainer,
      );
    }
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
      final label = bay.occupied ? 'Full' : bay.reserved ? 'Held' : 'Free';
      _text(canvas, bay.code, bay.rect.center - const Offset(0, 6), size: 9);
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
      for (final bay in bays) {
        final dot = bay.occupied ? AppColors.occupied : bay.reserved ? AppColors.reserved : AppColors.available;
        canvas.drawCircle(bay.rect.topRight + const Offset(-8, 8), 4, Paint()..color = dot);
      }
    }
    _gate(canvas, const Offset(72, YardDesign.laneY - 18), entryOpen);
    _gate(canvas, const Offset(888, YardDesign.laneY - 18), exitOpen);
    _text(canvas, 'ENTRY', const Offset(48, YardDesign.laneY - 28));
    _text(canvas, 'EXIT', const Offset(912, YardDesign.laneY - 28));
    for (var i = 0; i < fleet.length; i++) {
      final mark = fleet[i];
      _vehicle(
        canvas,
        mark.at,
        mark.angle,
        mark.bike,
        VehicleArt.palette[1 + i % (VehicleArt.palette.length - 1)],
      );
    }
    if (showVehicle) {
      _vehicle(canvas, vehicle, rotation, vehicleIsBike, VehicleArt.palette.first, highlight: true);
    }
    canvas.restore();
  }

  void _vehicle(
    Canvas canvas,
    Offset at,
    double angle,
    bool bike,
    Color body, {
    bool highlight = false,
  }) {
    if (highlight) {
      canvas.drawCircle(
        at,
        30,
        Paint()..color = AppColors.secondaryContainer.withValues(alpha: 0.18),
      );
    }
    VehicleArt.topAt(
      canvas,
      at,
      angle,
      length: bike ? 30 : 46,
      breadth: bike ? 13 : 22,
      body: body,
      bike: bike,
    );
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
