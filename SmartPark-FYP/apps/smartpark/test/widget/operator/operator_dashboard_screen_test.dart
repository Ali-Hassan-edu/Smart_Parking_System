import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart';

void main() {
  testWidgets('operator dashboard shows its title', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OperatorDashboardScreen())),
    );
    expect(find.text('Operator'), findsWidgets);
  });
}
