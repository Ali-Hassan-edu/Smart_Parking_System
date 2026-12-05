import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';

final driverMenuKey = GlobalKey<ScaffoldState>();

void openDriverMenu() {
  driverMenuKey.currentState?.openDrawer();
}

class DriverMenuButton extends StatelessWidget {
  const DriverMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Menu',
      onPressed: () => ShellMenu.openOf(context, fallback: openDriverMenu),
      icon: const Icon(Icons.menu),
    );
  }
}

class DriverSideMenu extends ConsumerWidget {
  const DriverSideMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = session?.fullName.trim().isNotEmpty == true
        ? session!.fullName.trim()
        : 'Driver';
    final location = GoRouterState.of(context).uri.path;
    return Drawer(
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.primary,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'SmartPark',
                    style: TextStyle(
                      color: AppColors.secondaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.onPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session?.email ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFFD0E5F9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _Item(
                    icon: Icons.grid_view,
                    label: 'Parking bays',
                    selected: location.startsWith(RoutePaths.driverHome),
                    onTap: () => _go(context, RoutePaths.driverHome),
                  ),
                  _Item(
                    icon: Icons.event_note_outlined,
                    label: 'My bookings',
                    selected: location.startsWith(RoutePaths.myBookings),
                    onTap: () => _go(context, RoutePaths.myBookings),
                  ),
                  _Item(
                    icon: Icons.timeline_outlined,
                    label: 'Busy hours',
                    selected: location.startsWith(RoutePaths.parkingPrediction),
                    onTap: () => _go(context, RoutePaths.parkingPrediction),
                  ),
                  _Item(
                    icon: Icons.history,
                    label: 'Parking history',
                    selected: location.startsWith(RoutePaths.parkingHistory),
                    onTap: () => _go(context, RoutePaths.parkingHistory),
                  ),
                  const Divider(height: 24),
                  _Item(
                    icon: Icons.directions_car_outlined,
                    label: 'My vehicles',
                    selected: location.startsWith(RoutePaths.myVehicles),
                    onTap: () => _go(context, RoutePaths.myVehicles),
                  ),
                  _Item(
                    icon: Icons.account_balance_wallet_outlined,
                    label: 'Wallet',
                    selected: location.startsWith(RoutePaths.wallet),
                    onTap: () => _go(context, RoutePaths.wallet),
                  ),
                  _Item(
                    icon: Icons.person_outline,
                    label: 'Profile',
                    selected: location.startsWith(RoutePaths.profile),
                    onTap: () => _go(context, RoutePaths.profile),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.occupied),
              title: const Text(
                'Sign out',
                style: TextStyle(
                  color: AppColors.occupied,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () async {
                Navigator.pop(context);
                await ref.read(authSessionControllerProvider.notifier).logout();
                if (context.mounted) {
                  context.go(RoutePaths.login);
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  void _go(BuildContext context, String path) {
    final router = GoRouter.of(context);
    Navigator.pop(context);
    router.go(path);
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        icon,
        color: selected ? AppColors.secondary : AppColors.primary,
      ),
      title: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          color: selected ? AppColors.secondary : AppColors.onSurface,
        ),
      ),
      selected: selected,
      selectedTileColor: AppColors.surfaceLow,
      onTap: onTap,
    );
  }
}
