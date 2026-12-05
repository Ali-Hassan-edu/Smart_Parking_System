import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';

void main() {
  // The SmartPark Central rows: north aisle bays, lane bays and the bike row.
  final bays = [
    for (final y in [20.0, 128.0, 240.0, 348.0])
      for (var i = 0; i < 10; i++) Rect.fromLTWH(48 + i * 90.0, y, 72, 52),
  ];

  test('every bay leaves through the exit gate, never back toward the entry', () {
    for (final bay in bays) {
      final route = YardDesign.departure(bay);
      expect(route.first, bay.center);
      expect(route.last, YardDesign.outside);
      expect(route.last.dx, greaterThan(YardDesign.exit.dx));
      for (var i = 1; i < route.length; i++) {
        expect(
          route[i].dx,
          greaterThanOrEqualTo(route[i - 1].dx),
          reason: 'bay $bay turns west at leg $i',
        );
      }
      // Nothing on the way out reaches the entry side of the bay.
      expect(route.every((point) => point.dx >= bay.center.dx), isTrue);
    }
  });

  test('aisle bays cross to the lane through the gap east of the bay', () {
    for (final bay in bays.where((item) => (item.center.dy - YardDesign.laneY).abs() >= 80)) {
      final route = YardDesign.departure(bay);
      final crossing = route[2].dx;
      final next = bays.where((item) => item.top == bay.top && item.left > bay.left);
      expect(crossing, greaterThan(bay.right));
      if (next.isNotEmpty) {
        expect(crossing, lessThan(next.first.left));
      }
    }
  });
}
