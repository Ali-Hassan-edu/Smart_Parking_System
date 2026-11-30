import 'package:flutter/material.dart';
import 'package:smartpark/features/simulation/presentation/painters/parking_lot_painter.dart';

class SimulationCanvas extends StatelessWidget {
  const SimulationCanvas({
    this.label = 'InteractiveViewer',
    this.bays = const [],
    super.key,
  });

  final String label;
  final List<BayMark> bays;

  @override
  Widget build(BuildContext context) {
    return InteractiveViewer(
      child: CustomPaint(
        painter: ParkingLotPainter(bays: bays),
        child: const SizedBox(width: 520, height: 280),
      ),
    );
  }
}
