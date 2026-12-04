import 'package:flutter/material.dart';

/// Design space for the SmartPark Central yard.
/// Slot geometry in Supabase uses the same coordinates.
abstract final class YardDesign {
  static const width = 960.0;
  static const height = 420.0;
  static const aspect = width / height;
  static const laneY = 210.0;
  static const entry = Offset(36, laneY);
  static const exit = Offset(924, laneY);

  static List<Offset> approach(Rect bay) {
    final center = bay.center;
    final besideLane = (center.dy - laneY).abs() < 80;
    if (besideLane) {
      return [entry, Offset(center.dx, laneY), center];
    }
    final gutterX = bay.left - 10;
    final aisleY = center.dy < laneY ? laneY - 110 : laneY + 110;
    return [
      entry,
      Offset(gutterX, laneY),
      Offset(gutterX, aisleY),
      Offset(center.dx, aisleY),
      center,
    ];
  }

  static List<Offset> departure(Rect bay) {
    final inbound = approach(bay);
    return [for (final point in inbound.reversed) point];
  }

  static Offset pointAt(List<Offset> points, double t) {
    if (points.isEmpty) {
      return entry;
    }
    if (points.length == 1) {
      return points.first;
    }
    final clamped = t.clamp(0.0, 1.0);
    final spans = points.length - 1;
    final position = clamped * spans;
    final index = position.floor().clamp(0, spans - 1);
    final local = position - index;
    return Offset.lerp(points[index], points[index + 1], local)!;
  }
}
