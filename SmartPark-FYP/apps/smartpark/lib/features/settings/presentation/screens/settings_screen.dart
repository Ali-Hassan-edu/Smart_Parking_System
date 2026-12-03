import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Settings')),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Edit profile'),
            onTap: () => context.go(RoutePaths.editProfile),
          ),
          const AppearanceChoices(),
          ListTile(
            title: const Text('Notifications'),
            onTap: () => context.go(RoutePaths.notifications),
          ),
          ListTile(
            title: const Text('Parking prediction'),
            onTap: () => context.go(RoutePaths.parkingPrediction),
          ),
          ListTile(
            title: const Text('Parking history'),
            onTap: () => context.go(RoutePaths.parkingHistory),
          ),
          const ListTile(
            title: Text('Arrival hold'),
            subtitle: Text('A confirmed reservation is held until 15 minutes after the scheduled arrival.'),
          ),
          const ListTile(
            title: Text('Checkout'),
            subtitle: Text('The quoted fee is frozen for 10 minutes. Payment does not add a second charge at the exit.'),
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            title: const Text('Sign out'),
            onTap: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Sign out?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Stay')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sign out')),
                  ],
                ),
              );
              if (confirmed == true) {
                await ref.read(authSessionControllerProvider.notifier).logout();
                if (context.mounted) {
                  context.go(RoutePaths.login);
                }
              }
            },
          ),
        ],
      ),
    );
  }
}
