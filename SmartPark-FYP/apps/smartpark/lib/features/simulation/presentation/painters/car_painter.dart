import 'package:flutter/material.dart';

class CarPainter extends CustomPainter {
  const CarPainter({this.color = const Color(0xFF172B3A)});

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
  bool shouldRepaint(covariant CarPainter oldDelegate) =>
      oldDelegate.color != color;
}
