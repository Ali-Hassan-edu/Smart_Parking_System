import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

const driverDestinations = <ShellDestination>[
  ShellDestination(
    label: 'Home',
    path: RoutePaths.driverHome,
    icon: Icons.home_outlined,
  ),
  ShellDestination(
    label: 'Parking',
    path: RoutePaths.parkingDiscovery,
    icon: Icons.local_parking_outlined,
  ),
  ShellDestination(
    label: 'Bookings',
    path: RoutePaths.myBookings,
    icon: Icons.event_note_outlined,
  ),
  ShellDestination(
    label: 'Wallet',
    path: RoutePaths.wallet,
    icon: Icons.account_balance_wallet_outlined,
  ),
  ShellDestination(
    label: 'Profile',
    path: RoutePaths.profile,
    icon: Icons.person_outline,
  ),
];

class DriverBottomNavigation extends StatelessWidget {
  const DriverBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    return Material(
      color: AppColors.surface,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (final destination in driverDestinations)
                Expanded(
                  child: InkWell(
                    onTap: () => context.go(destination.path),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          destination.icon,
                          size: 22,
                          color: location.startsWith(destination.path)
                              ? AppColors.secondary
                              : AppColors.secondaryText,
                        ),
                        const SizedBox(height: 2),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          child: Text(
                            destination.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: location.startsWith(destination.path)
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: location.startsWith(destination.path)
                                  ? AppColors.secondary
                                  : AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
