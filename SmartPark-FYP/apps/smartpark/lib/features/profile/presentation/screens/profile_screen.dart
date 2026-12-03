import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const DriverMenuButton(), title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            session?.fullName.isNotEmpty == true ? session!.fullName : 'Driver',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(session?.email ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(session?.role.name ?? ''),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'My vehicles',
            onPressed: () => context.go(RoutePaths.myVehicles),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Settings',
            onPressed: () => context.go(RoutePaths.settings),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Sign out',
            onPressed: () async {
              await ref.read(authSessionControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go(RoutePaths.login);
              }
            },
          ),
        ],
      ),
    );
  }
}
