import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

/// The phone app is the driver app. Staff and the yard simulation run in the browser.
class StaffWebScreen extends ConsumerWidget {
  const StaffWebScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Staff')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: const [
          Text(
            'Open the yard in the browser',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
              height: 1.2,
            ),
          ),
          SizedBox(height: 12),
          Text(
            'This phone is the driver app. The operator, the administrator, and the vehicle simulation run in the browser. Sign in there as staff. A car is drawn only after Supabase authorizes entry, then it drives to the booked bay.',
            style: TextStyle(fontSize: 16, height: 1.4),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: PrimaryButton(
            label: 'Sign out',
            icon: Icons.logout,
            onPressed: () async {
              await ref.read(authSessionControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go(RoutePaths.login);
              }
            },
          ),
        ),
      ),
    );
  }
}
