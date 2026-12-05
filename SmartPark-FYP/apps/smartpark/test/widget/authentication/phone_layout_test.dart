import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/theme/app_theme.dart';
import 'package:smartpark/features/authentication/presentation/screens/login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/register_screen.dart';
import 'package:smartpark/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:smartpark/features/vehicles/presentation/widgets/vehicle_form.dart';

void main() {
  Future<void> pumpPhone(WidgetTester tester, Widget home) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: AppTheme.light(), home: home),
      ),
    );
    await tester.pump();
  }

  testWidgets('onboarding fits a phone', (tester) async {
    await pumpPhone(tester, const OnboardingScreen());
    expect(find.text('Find parking before you arrive.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('login fits a phone', (tester) async {
    await pumpPhone(tester, const LoginScreen());
    expect(find.text('Welcome back'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('registration fits a phone', (tester) async {
    await pumpPhone(tester, const RegisterScreen());
    expect(find.text('Create an account'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('vehicle form fits a phone', (tester) async {
    await pumpPhone(
      tester,
      Scaffold(
        body: VehicleForm(
          onSubmit:
              ({
                required String plateNumber,
                required String make,
                required String modelName,
                required String color,
                required String nickname,
                required bool isDefault,
                required VehicleType type,
              }) async {},
        ),
      ),
    );
    expect(find.text('Motorcycle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
