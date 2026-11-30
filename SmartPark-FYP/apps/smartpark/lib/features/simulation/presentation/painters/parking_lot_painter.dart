import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';

class BayMark {
  const BayMark({
    required this.code,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    required this.occupied,
    required this.sensorHealthy,
  });

  final String code;
  final double x;
  final double y;
  final double width;
  final double height;
  final bool occupied;
  final bool sensorHealthy;
}

class ParkingLotPainter extends CustomPainter {
  const ParkingLotPainter({
    this.color = const Color(0xFF172B3A),
    this.bays = const [],
  });

  final Color color;
  final List<BayMark> bays;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      outline,
    );
    if (bays.isEmpty) {
      return;
    }
    final lane = Paint()..color = AppColors.border;
    canvas.drawRect(
      Rect.fromLTWH(16, size.height * 0.42, size.width - 32, 28),
      lane,
    );
    _label(canvas, 'Entry', const Offset(8, 8));
    _label(canvas, 'Exit', Offset(size.width - 48, 8));
    for (final bay in bays) {
      final fill = Paint()
        ..color = bay.occupied
            ? AppColors.occupied.withValues(alpha: 0.25)
            : AppColors.available.withValues(alpha: 0.2);
      final rect = Rect.fromLTWH(bay.x, bay.y, bay.width, bay.height);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        fill,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        outline,
      );
      canvas.drawCircle(
        Offset(rect.right - 10, rect.top + 10),
        4,
        Paint()
          ..color = bay.sensorHealthy ? AppColors.accent : AppColors.offline,
      );
      _label(canvas, bay.code, rect.centerLeft + const Offset(8, -6));
    }
  }

  void _label(Canvas canvas, String text, Offset offset) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: AppColors.primary, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant ParkingLotPainter oldDelegate) {
    if (oldDelegate.color != color || oldDelegate.bays.length != bays.length) {
      return true;
    }
    for (var index = 0; index < bays.length; index++) {
      final current = bays[index];
      final previous = oldDelegate.bays[index];
      if (current.occupied != previous.occupied ||
          current.code != previous.code ||
          current.sensorHealthy != previous.sensorHealthy) {
        return true;
      }
    }
    return false;
  }
}
