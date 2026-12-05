import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/forms/change_password_sheet.dart';
import 'package:smartpark/shared/widgets/common/menu_tiles.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    var order = 0;
    Widget step(Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: StaggeredEntrance(index: order++, child: child),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Settings'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg,
            ),
            children: [
              step(
                HeroBanner(
                  eyebrow: 'Settings',
                  title: 'Account and app',
                  subtitle:
                      session?.email ?? 'Manage how SmartPark works for you.',
                  icon: Icons.tune_rounded,
                ),
              ),
              step(
                MenuGroup(
                  title: 'Account',
                  children: [
                    MenuTile(
                      icon: Icons.person_outline,
                      label: 'Edit profile',
                      subtitle: 'Change your display name',
                      color: AppColors.primary,
                      onTap: () => context.push(RoutePaths.editProfile),
                    ),
                    MenuTile(
                      icon: Icons.lock_outline,
                      label: 'Change password',
                      subtitle: 'Set a new sign-in password',
                      color: AppColors.accent,
                      onTap: () => showChangePasswordSheet(context),
                    ),
                    MenuTile(
                      icon: Icons.notifications_outlined,
                      label: 'Notifications',
                      subtitle: 'Booking, gate and payment updates',
                      color: AppColors.specialSlot,
                      onTap: () => context.push(RoutePaths.notifications),
                    ),
                  ],
                ),
              ),
              step(
                MenuGroup(
                  title: 'Parking',
                  children: [
                    MenuTile(
                      icon: Icons.directions_car_outlined,
                      label: 'My vehicles',
                      color: AppColors.accent,
                      onTap: () => context.push(RoutePaths.myVehicles),
                    ),
                    MenuTile(
                      icon: Icons.account_balance_wallet_outlined,
                      label: 'Demo wallet',
                      color: AppColors.available,
                      onTap: () => context.push(RoutePaths.wallet),
                    ),
                    MenuTile(
                      icon: Icons.insights_outlined,
                      label: 'Busy hours',
                      color: AppColors.reserved,
                      onTap: () => context.push(RoutePaths.parkingPrediction),
                    ),
                    MenuTile(
                      icon: Icons.history_rounded,
                      label: 'Parking history',
                      color: AppColors.outline,
                      onTap: () => context.push(RoutePaths.parkingHistory),
                    ),
                  ],
                ),
              ),
              step(
                const MenuGroup(
                  title: 'How SmartPark works',
                  children: [
                    MenuTile(
                      icon: Icons.timer_outlined,
                      label: 'Arrival hold · 15 minutes',
                      subtitle:
                          'A reservation stays open until 15 minutes after the scheduled arrival.',
                      color: AppColors.reserved,
                    ),
                    MenuTile(
                      icon: Icons.sensors_rounded,
                      label: 'Occupancy confirmation',
                      subtitle:
                          'A bay counts as occupied after three matching sensor readings.',
                      color: AppColors.accent,
                    ),
                    MenuTile(
                      icon: Icons.receipt_long_outlined,
                      label: 'Checkout',
                      subtitle:
                          'The quoted fee is frozen for 10 minutes. Paying does not add a second charge at the exit.',
                      color: AppColors.available,
                    ),
                  ],
                ),
              ),
              step(
                MenuGroup(
                  title: 'Support',
                  children: [
                    MenuTile(
                      icon: Icons.support_agent_outlined,
                      label: 'Help and support',
                      color: AppColors.primary,
                      onTap: () => context.push(RoutePaths.helpSupport),
                    ),
                    MenuTile(
                      icon: Icons.info_outline,
                      label: 'About SmartPark',
                      color: AppColors.outline,
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'SmartPark',
                        applicationVersion: '1.0.0',
                        applicationLegalese:
                            'Smart Parking Management System. Payments use a demo wallet only.',
                      ),
                    ),
                  ],
                ),
              ),
              step(
                MenuGroup(
                  children: [
                    MenuTile(
                      icon: Icons.logout_rounded,
                      label: 'Sign out',
                      destructive: true,
                      onTap: () async {
                        if (!await confirmSignOut(context)) return;
                        await ref
                            .read(authSessionControllerProvider.notifier)
                            .logout();
                        if (context.mounted) context.go(RoutePaths.login);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
