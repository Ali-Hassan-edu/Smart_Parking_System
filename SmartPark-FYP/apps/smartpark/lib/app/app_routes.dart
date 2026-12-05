import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/features/authentication/presentation/states/auth_session_state.dart';
import 'package:smartpark/features/authentication/presentation/screens/admin_login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/otp_verification_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/register_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/reset_password_screen.dart';
import 'package:smartpark/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/staff_web_screen.dart';
import 'package:smartpark/features/splash/presentation/screens/splash_screen.dart';

String? signedInHome(AuthSessionState auth, String location) {
  const gated = {RoutePaths.login, RoutePaths.adminLogin, RoutePaths.register};
  if (auth.signedIn && gated.contains(location)) {
    return AuthGuard.homeFor(auth.session?.role);
  }
  return null;
}

List<RouteBase> buildPublicRoutes(AuthSessionState Function() readAuth) {
  return [
    GoRoute(
      path: RoutePaths.forgotPassword,
      name: RouteNames.forgotPassword,
      builder: (context, state) => const ForgotPasswordScreen(),
    ),
    GoRoute(
      path: RoutePaths.resetPassword,
      name: RouteNames.resetPassword,
      builder: (context, state) => const ResetPasswordScreen(),
    ),
    GoRoute(
      path: RoutePaths.adminLogin,
      name: RouteNames.adminLogin,
      redirect: (BuildContext context, GoRouterState state) =>
          signedInHome(readAuth(), state.uri.path),
      builder: (context, state) => Theme(
        data: AdminConsoleTheme.apply(
          Theme.of(context),
          reduceMotion: MediaQuery.disableAnimationsOf(context),
        ),
        child: const AdminLoginScreen(),
      ),
    ),
    GoRoute(
      path: RoutePaths.onboarding,
      name: RouteNames.onboarding,
      // Onboarding is part of the phone app only; the web portal is for staff.
      redirect: (context, state) => kIsWeb ? RoutePaths.adminLogin : null,
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: RoutePaths.otpVerification,
      name: RouteNames.otpVerification,
      builder: (context, state) => const OtpVerificationScreen(),
    ),
    GoRoute(
      path: RoutePaths.register,
      name: RouteNames.register,
      redirect: (context, state) => signedInHome(readAuth(), state.uri.path),
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: RoutePaths.staffOnWeb,
      name: RouteNames.staffOnWeb,
      builder: (context, state) => const StaffWebScreen(),
    ),
    GoRoute(
      path: RoutePaths.splash,
      name: RouteNames.splash,
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: RoutePaths.login,
      name: RouteNames.login,
      redirect: (context, state) => signedInHome(readAuth(), state.uri.path),
      builder: (context, state) => const LoginScreen(),
    ),
  ];
}
