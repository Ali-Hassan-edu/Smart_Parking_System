import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/common/account_menu.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          MenuPanel(
            title: 'Account',
            actions: [
              MenuAction(icon: Icons.person_outline, label: 'Edit profile', onTap: () => context.go(RoutePaths.editProfile)),
              MenuAction(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () => context.go(RoutePaths.notifications)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              'APPEARANCE',
              style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.6),
            ),
          ),
          const Material(
            color: AppColors.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              side: BorderSide(color: AppColors.border),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: AppearanceChoices(),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          MenuPanel(
            title: 'Parking',
            actions: [
              MenuAction(
                icon: Icons.insights_outlined,
                label: 'Parking prediction',
                onTap: () => context.go(RoutePaths.parkingPrediction),
              ),
              MenuAction(
                icon: Icons.history,
                label: 'Parking history',
                onTap: () => context.go(RoutePaths.parkingHistory),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const _Note(
            title: 'Arrival hold',
            body: 'A confirmed reservation stays open until 15 minutes after the scheduled arrival.',
          ),
          const SizedBox(height: AppSpacing.sm),
          const _Note(
            title: 'Checkout',
            body: 'The quoted fee is frozen for 10 minutes. Paying does not add a second charge at the exit.',
          ),
          const SizedBox(height: AppSpacing.md),
          MenuPanel(
            actions: [
              MenuAction(
                icon: Icons.logout,
                label: 'Sign out',
                destructive: true,
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Sign out?'),
                      content: const Text('You can sign in again with the same account.'),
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
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
          const SizedBox(height: 4),
          Text(body, style: const TextStyle(color: AppColors.secondaryText, height: 1.35)),
        ],
      ),
    );
  }
}
