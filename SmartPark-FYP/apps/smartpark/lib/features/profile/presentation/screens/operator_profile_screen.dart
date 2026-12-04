import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/common/account_menu.dart';

class OperatorProfileScreen extends ConsumerWidget {
  const OperatorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = session?.fullName.trim().isNotEmpty == true ? session!.fullName.trim() : 'Operator';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AccountHeader(name: name, email: session?.email ?? '', role: session?.role.name ?? 'operator'),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'You can open the gate, record a walk-in, and complete a visit only for facilities assigned to this account.',
            style: TextStyle(color: AppColors.secondaryText, height: 1.4),
          ),
          const SizedBox(height: AppSpacing.lg),
          MenuPanel(
            actions: [
              MenuAction(
                icon: Icons.logout,
                label: 'Sign out',
                destructive: true,
                onTap: () async {
                  await ref.read(authSessionControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go(RoutePaths.adminLogin);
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
