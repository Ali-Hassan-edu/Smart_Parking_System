import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart';

void main() {
  testWidgets('operator dashboard shows its placeholder title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OperatorDashboardScreen()));
    expect(find.text('Operator dashboard'), findsWidgets);
  });
}
