import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';

void main() {
  testWidgets('admin dashboard shows its title', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: AdminDashboardScreen())),
    );
    expect(find.text('Administrator'), findsWidgets);
  });
}
