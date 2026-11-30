import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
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
    var index = 0;
    for (
      var destinationIndex = 0;
      destinationIndex < driverDestinations.length;
      destinationIndex++
    ) {
      if (location.startsWith(driverDestinations[destinationIndex].path)) {
        index = destinationIndex;
      }
    }
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (selected) {
        context.go(driverDestinations[selected].path);
      },
      destinations: [
        for (final destination in driverDestinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            label: destination.label,
          ),
      ],
    );
  }
}
