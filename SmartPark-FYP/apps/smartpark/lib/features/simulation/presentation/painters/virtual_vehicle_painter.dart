import 'package:flutter/material.dart';

class VirtualVehiclePainter extends CustomPainter {
  const VirtualVehiclePainter({this.color = const Color(0xFF172B3A)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant VirtualVehiclePainter oldDelegate) =>
      oldDelegate.color != color;
}
