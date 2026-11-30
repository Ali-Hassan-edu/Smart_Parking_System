import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/outline_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/buttons/secondary_button.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Splash',
      title: 'SmartPark',
      subtitle: 'Software-based intelligent parking simulation',
      actions: [
        PrimaryButton(
          label: 'Driver',
          onPressed: () => context.go(RoutePaths.driverHome),
        ),
        const SizedBox(height: AppSpacing.sm),
        SecondaryButton(
          label: 'Administrator',
          onPressed: () => context.go(RoutePaths.adminDashboard),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlineButton(
          label: 'Operator',
          onPressed: () => context.go(RoutePaths.operatorDashboard),
        ),
        const SizedBox(height: AppSpacing.sm),
        OutlineButton(
          label: 'Sign in',
          onPressed: () => context.go(RoutePaths.login),
        ),
        if (!kReleaseMode) ...[
          const SizedBox(height: AppSpacing.sm),
          OutlineButton(
            label: 'Screen gallery',
            onPressed: () => context.go(RoutePaths.devGallery),
          ),
        ],
      ],
    );
  }
}
