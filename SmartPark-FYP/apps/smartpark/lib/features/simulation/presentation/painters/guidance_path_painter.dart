import 'package:flutter/material.dart';

class GuidancePathPainter extends CustomPainter {
  const GuidancePathPainter({this.color = const Color(0xFF172B3A)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);
  }

  @override
  bool shouldRepaint(covariant GuidancePathPainter oldDelegate) =>
      oldDelegate.color != color;
}
