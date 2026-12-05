import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';
import 'package:smartpark/shared/widgets/navigation/staff_sidebar.dart';

const destinations = <ShellDestination>[
  ShellDestination(
    group: 'Overview',
    label: 'Dashboard',
    path: RoutePaths.operatorDashboard,
    icon: Icons.dashboard_outlined,
  ),
  ShellDestination(
    group: 'Overview',
    label: 'Live map',
    path: RoutePaths.operatorLiveParking,
    icon: Icons.map_outlined,
  ),
  ShellDestination(
    group: 'Arrivals',
    label: 'Pending arrivals',
    path: RoutePaths.operatorPendingArrivals,
    icon: Icons.login,
  ),
  ShellDestination(
    group: 'Arrivals',
    label: 'Verify ticket',
    path: RoutePaths.operatorVerifyTicket,
    icon: Icons.qr_code_scanner,
  ),
  ShellDestination(
    group: 'Arrivals',
    label: 'Walk-in',
    path: RoutePaths.operatorWalkInRegistration,
    icon: Icons.directions_car_outlined,
  ),
  ShellDestination(
    group: 'Sessions',
    label: 'Active sessions',
    path: RoutePaths.operatorActiveSessions,
    icon: Icons.timer_outlined,
  ),
  ShellDestination(
    group: 'Sessions',
    label: 'Entry gate',
    path: RoutePaths.operatorGateControl,
    icon: Icons.sensor_door_outlined,
  ),
  ShellDestination(
    group: 'Sessions',
    label: 'Exit check',
    path: RoutePaths.operatorExitValidation,
    icon: Icons.logout,
  ),
  ShellDestination(
    group: 'Monitoring',
    label: 'Simulator',
    path: RoutePaths.operatorSimulator,
    icon: Icons.play_circle_outline,
  ),
  ShellDestination(
    group: 'Monitoring',
    label: 'Alerts',
    path: RoutePaths.operatorSensorAlerts,
    icon: Icons.notification_important_outlined,
  ),
  ShellDestination(
    group: 'Monitoring',
    label: 'Logs',
    path: RoutePaths.operatorActivityLogs,
    icon: Icons.receipt_long_outlined,
  ),
  ShellDestination(
    group: 'Account',
    label: 'Profile & settings',
    path: RoutePaths.operatorProfile,
    icon: Icons.person_outline,
  ),
];

class OperatorSidebar extends StatelessWidget {
  const OperatorSidebar({
    this.collapsed = false,
    this.onToggle,
    this.onNavigate,
    super.key,
  });

  final bool collapsed;
  final VoidCallback? onToggle;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    return StaffSidebar(
      items: destinations,
      location: GoRouterState.of(context).uri.path,
      consoleLabel: 'Operator desk',
      profilePath: RoutePaths.operatorProfile,
      collapsed: collapsed,
      onToggle: onToggle,
      onNavigate: onNavigate,
    );
  }
}
