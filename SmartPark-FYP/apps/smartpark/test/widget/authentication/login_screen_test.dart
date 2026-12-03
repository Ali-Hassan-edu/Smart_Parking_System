import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/authentication/presentation/screens/login_screen.dart';

void main() {
  testWidgets('login screen shows its title', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginScreen())),
    );
    expect(find.text('Welcome back'), findsWidgets);
  });
}
