import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/common/menu_tiles.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = session?.fullName.trim().isNotEmpty == true
        ? session!.fullName.trim()
        : 'Driver';
    final email = session?.email ?? '';
    final vehicles = ref.watch(myVehiclesProvider).valueOrNull;
    final bookings = ref.watch(myBookingsProvider).valueOrNull;
    final wallet = ref.watch(demoWalletProvider).valueOrNull;
    final visits = bookings
        ?.where((item) => item.status == BookingStatus.completed)
        .length;
    var order = 0;
    Widget step(Widget child) =>
        StaggeredEntrance(index: order++, child: child);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const DriverMenuButton(),
        title: const Text('Profile'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => context.push(RoutePaths.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(myVehiclesProvider);
          ref.invalidate(myBookingsProvider);
          ref.invalidate(demoWalletProvider);
          await Future<void>.delayed(const Duration(milliseconds: 400));
        },
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg * 2,
              ),
              children: [
                step(
                  _ProfileHero(
                    name: name,
                    email: email,
                    role: session?.role.name ?? 'driver',
                    onEdit: () => context.push(RoutePaths.editProfile),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                step(
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(
                          icon: Icons.directions_car_filled_outlined,
                          label: 'Vehicles',
                          value: vehicles?.length.toDouble(),
                          format: (v) => v.round().toString(),
                          onTap: () => context.push(RoutePaths.myVehicles),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Stat(
                          icon: Icons.verified_outlined,
                          label: 'Visits',
                          value: visits?.toDouble(),
                          format: (v) => v.round().toString(),
                          onTap: () => context.push(RoutePaths.parkingHistory),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Stat(
                          icon: Icons.account_balance_wallet_outlined,
                          label: wallet?.currency ?? 'Wallet',
                          value: wallet == null
                              ? null
                              : wallet.balanceMinor / 100,
                          format: (v) => v.toStringAsFixed(0),
                          onTap: () => context.push(RoutePaths.wallet),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                step(
                  MenuGroup(
                    title: 'Parking',
                    children: [
                      MenuTile(
                        icon: Icons.event_note_outlined,
                        label: 'My bookings',
                        subtitle: 'Upcoming passes and past visits',
                        onTap: () => context.push(RoutePaths.myBookings),
                      ),
                      MenuTile(
                        icon: Icons.directions_car_outlined,
                        label: 'My vehicles',
                        subtitle: 'Plates used for reservations',
                        color: AppColors.accent,
                        onTap: () => context.push(RoutePaths.myVehicles),
                      ),
                      MenuTile(
                        icon: Icons.insights_outlined,
                        label: 'Busy hours',
                        subtitle: 'When bays usually fill up',
                        color: AppColors.reserved,
                        onTap: () => context.push(RoutePaths.parkingPrediction),
                      ),
                      MenuTile(
                        icon: Icons.account_balance_wallet_outlined,
                        label: 'Demo wallet',
                        subtitle: wallet?.label ?? 'Balance and top-ups',
                        color: AppColors.available,
                        onTap: () => context.push(RoutePaths.wallet),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                step(
                  MenuGroup(
                    title: 'Account',
                    children: [
                      MenuTile(
                        icon: Icons.person_outline,
                        label: 'Edit profile',
                        subtitle: 'Your display name',
                        color: AppColors.primary,
                        onTap: () => context.push(RoutePaths.editProfile),
                      ),
                      MenuTile(
                        icon: Icons.notifications_outlined,
                        label: 'Notifications',
                        color: AppColors.specialSlot,
                        onTap: () => context.push(RoutePaths.notifications),
                      ),
                      MenuTile(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        subtitle: 'Password, rules and support',
                        color: AppColors.outline,
                        onTap: () => context.push(RoutePaths.settings),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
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
      ),
    );
  }
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.name,
    required this.email,
    required this.role,
    required this.onEdit,
  });

  final String name;
  final String email;
  final String role;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return HeroBanner(
      eyebrow: DateTimeUtils.words(role),
      title: name,
      subtitle: email,
      icon: Icons.verified_user_outlined,
      footer: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.6, end: 1),
            duration: const Duration(milliseconds: 600),
            curve: Curves.elasticOut,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: SweepGradient(
                  colors: [
                    AppColors.secondaryContainer,
                    AppColors.accent,
                    AppColors.secondaryContainer,
                  ],
                ),
              ),
              child: CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.primary,
                child: Text(
                  initials.isEmpty ? 'D' : initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Text(
              'Signed in on SmartPark. Passes, receipts and wallet are tied to this account.',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(width: 8),
          PressableScale(
            onTap: onEdit,
            child: FilledButton.tonalIcon(
              onPressed: onEdit,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                visualDensity: VisualDensity.compact,
              ),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit'),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.label,
    required this.value,
    required this.format,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final double? value;
  final String Function(double) format;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 20, color: AppColors.secondary),
                const SizedBox(height: 10),
                value == null
                    ? const Text(
                        '—',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.outline,
                        ),
                      )
                    : AnimatedNumber(
                        value: value!,
                        format: format,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
