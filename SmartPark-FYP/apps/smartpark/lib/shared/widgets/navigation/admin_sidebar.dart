import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

const destinations = <ShellDestination>[
  ShellDestination(
    label: 'Dashboard',
    path: RoutePaths.adminDashboard,
    icon: Icons.dashboard_outlined,
  ),
  ShellDestination(
    label: 'Live',
    path: RoutePaths.adminLiveParking,
    icon: Icons.map_outlined,
  ),
  ShellDestination(
    label: 'Facilities',
    path: RoutePaths.adminFacilities,
    icon: Icons.apartment_outlined,
  ),
  ShellDestination(
    label: 'Slots',
    path: RoutePaths.adminParkingSlots,
    icon: Icons.grid_view_outlined,
  ),
  ShellDestination(
    label: 'Reservations',
    path: RoutePaths.adminReservations,
    icon: Icons.event_available_outlined,
  ),
  ShellDestination(
    label: 'Sessions',
    path: RoutePaths.adminParkingSessions,
    icon: Icons.timer_outlined,
  ),
  ShellDestination(
    label: 'Gates',
    path: RoutePaths.adminGateControl,
    icon: Icons.sensor_door_outlined,
  ),
  ShellDestination(
    label: 'Simulation',
    path: RoutePaths.simulationDashboard,
    icon: Icons.play_circle_outline,
  ),
  ShellDestination(
    label: 'Sensors',
    path: RoutePaths.adminSensorHealth,
    icon: Icons.sensors_outlined,
  ),
  ShellDestination(
    label: 'Analytics',
    path: RoutePaths.adminAnalytics,
    icon: Icons.insights_outlined,
  ),
  ShellDestination(
    label: 'Users',
    path: RoutePaths.adminUsers,
    icon: Icons.group_outlined,
  ),
  ShellDestination(
    label: 'Settings',
    path: RoutePaths.adminSettings,
    icon: Icons.settings_outlined,
  ),
];

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({this.collapsed = false, this.onToggle, super.key});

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
