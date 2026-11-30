import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/simulation/presentation/painters/parking_lot_painter.dart';
import 'package:smartpark/features/simulation/presentation/widgets/simulation_canvas.dart';

void main() {
  testWidgets('simulation canvas paints a lot outline', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SimulationCanvas())),
    );
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is CustomPaint && widget.painter is ParkingLotPainter,
      ),
      findsOneWidget,
    );
  });
}
