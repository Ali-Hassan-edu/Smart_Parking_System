import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/common/account_menu.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = session?.fullName.trim().isNotEmpty == true ? session!.fullName.trim() : 'Driver';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const DriverMenuButton(), title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          AccountHeader(name: name, email: session?.email ?? '', role: session?.role.name ?? 'driver'),
          const SizedBox(height: AppSpacing.lg),
          MenuPanel(
            title: 'Account',
            actions: [
              MenuAction(
                icon: Icons.directions_car_outlined,
                label: 'My vehicles',
                subtitle: 'Plates used for reservations',
                onTap: () => context.go(RoutePaths.myVehicles),
              ),
              MenuAction(
                icon: Icons.settings_outlined,
                label: 'Settings',
                subtitle: 'Profile, appearance, and history',
                onTap: () => context.go(RoutePaths.settings),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          MenuPanel(
            actions: [
              MenuAction(
                icon: Icons.logout,
                label: 'Sign out',
                destructive: true,
                onTap: () async {
                  await ref.read(authSessionControllerProvider.notifier).logout();
                  if (context.mounted) {
                    context.go(RoutePaths.login);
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
