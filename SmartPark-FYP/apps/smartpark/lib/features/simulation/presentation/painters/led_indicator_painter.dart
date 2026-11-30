import 'package:flutter/material.dart';

class LedIndicatorPainter extends CustomPainter {
  const LedIndicatorPainter({this.color = const Color(0xFF172B3A)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 3, paint);
  }

  @override
  bool shouldRepaint(covariant LedIndicatorPainter oldDelegate) =>
      oldDelegate.color != color;
}
