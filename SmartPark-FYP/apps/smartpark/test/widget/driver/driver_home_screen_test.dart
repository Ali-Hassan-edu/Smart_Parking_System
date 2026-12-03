import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/driver_dashboard/presentation/screens/driver_home_screen.dart';

void main() {
  testWidgets('driver home shows its title', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: DriverHomeScreen())),
    );
    expect(find.text('Parking bays'), findsWidgets);
  });
}
