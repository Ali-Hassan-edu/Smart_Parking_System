import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

const destinations = <ShellDestination>[
  ShellDestination(
    label: 'Dashboard',
    path: RoutePaths.operatorDashboard,
    icon: Icons.dashboard_outlined,
  ),
  ShellDestination(
    label: 'Live',
    path: RoutePaths.operatorLiveParking,
    icon: Icons.map_outlined,
  ),
  ShellDestination(
    label: 'Arrivals',
    path: RoutePaths.operatorPendingArrivals,
    icon: Icons.login,
  ),
  ShellDestination(
    label: 'Sessions',
    path: RoutePaths.operatorActiveSessions,
    icon: Icons.timer_outlined,
  ),
  ShellDestination(
    label: 'Gates',
    path: RoutePaths.operatorGateControl,
    icon: Icons.sensor_door_outlined,
  ),
  ShellDestination(
    label: 'Simulator',
    path: RoutePaths.operatorSimulator,
    icon: Icons.play_circle_outline,
  ),
  ShellDestination(
    label: 'Alerts',
    path: RoutePaths.operatorSensorAlerts,
    icon: Icons.notification_important_outlined,
  ),
  ShellDestination(
    label: 'Profile',
    path: RoutePaths.operatorProfile,
    icon: Icons.person_outline,
  ),
];

class OperatorSidebar extends StatelessWidget {
  const OperatorSidebar({this.collapsed = false, this.onToggle, super.key});

  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final width = collapsed
        ? AppDimensions.sidebarCollapsedWidth
        : AppDimensions.sidebarWidth;
    return SizedBox(
      width: width,
      child: Material(
        child: ListView(
          children: [
            IconButton(
              tooltip: collapsed ? 'Expand' : 'Collapse',
              onPressed: onToggle,
              icon: Icon(collapsed ? Icons.chevron_right : Icons.chevron_left),
            ),
            for (final destination in destinations)
              ListTile(
                selected: location.startsWith(destination.path),
                leading: Icon(destination.icon),
                title: collapsed ? null : Text(destination.label),
                onTap: () => context.go(destination.path),
              ),
          ],
        ),
      ),
    );
  }
}
