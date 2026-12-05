import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/authentication/presentation/screens/admin_login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/register_screen.dart';
import 'package:smartpark/features/authentication/presentation/states/auth_session_state.dart';

void main() {
  for (final (width, reduced) in [(360.0, true), (1320.0, false)]) {
    testWidgets('auth forms fit at $width px and expose password visibility', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      for (final (screen, title) in [
        (const LoginScreen(), 'Welcome back'),
        (const RegisterScreen(), 'Create an account'),
        (const AdminLoginScreen(), 'Staff sign in'),
      ]) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey(title),
            overrides: [
              authSessionControllerProvider.overrideWith(_SignedOut.new),
            ],
            child: MaterialApp(
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reduced),
                child: child!,
              ),
              home: screen,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text(title), findsWidgets);
        final button = find.byTooltip('Show password').first;
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(find.byTooltip('Hide password'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }
}

class _SignedOut extends AuthSessionController {
  @override
  AuthSessionState build() => const AuthSessionState.initial();
}
