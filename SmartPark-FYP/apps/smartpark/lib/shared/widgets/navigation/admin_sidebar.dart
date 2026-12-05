import 'package:flutter/material.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';
import 'package:smartpark/shared/widgets/navigation/staff_sidebar.dart';

const destinations = <ShellDestination>[
  ShellDestination(
    group: 'Overview',
    label: 'Dashboard',
    path: RoutePaths.adminDashboard,
    icon: Icons.dashboard_outlined,
  ),
  ShellDestination(
    group: 'Overview',
    label: 'Live map',
    path: RoutePaths.adminLiveParking,
    icon: Icons.map_outlined,
  ),
  ShellDestination(
    group: 'Infrastructure',
    label: 'Facilities',
    path: RoutePaths.adminFacilities,
    icon: Icons.apartment_outlined,
  ),
  ShellDestination(
    group: 'Infrastructure',
    label: 'Floors',
    path: RoutePaths.adminFloors,
    icon: Icons.layers_outlined,
  ),
  ShellDestination(
    group: 'Infrastructure',
    label: 'Zones',
    path: RoutePaths.adminZones,
    icon: Icons.account_tree_outlined,
  ),
  ShellDestination(
    group: 'Infrastructure',
    label: 'Bays',
    path: RoutePaths.adminParkingSlots,
    icon: Icons.grid_view_outlined,
  ),
  ShellDestination(
    group: 'Infrastructure',
    label: 'Layout',
    path: RoutePaths.adminLayoutEditor,
    icon: Icons.dashboard_customize_outlined,
  ),
  ShellDestination(
    group: 'Operations',
    label: 'Reservations',
    path: RoutePaths.adminReservations,
    icon: Icons.event_available_outlined,
  ),
  ShellDestination(
    group: 'Operations',
    label: 'Calendar',
    path: RoutePaths.adminBookingCalendar,
    icon: Icons.calendar_month_outlined,
  ),
  ShellDestination(
    group: 'Operations',
    label: 'Sessions',
    path: RoutePaths.adminParkingSessions,
    icon: Icons.timer_outlined,
  ),
  ShellDestination(
    group: 'Operations',
    label: 'Gates',
    path: RoutePaths.adminGateControl,
    icon: Icons.sensor_door_outlined,
  ),
  ShellDestination(
    group: 'Operations',
    label: 'Gate log',
    path: RoutePaths.adminGateLogs,
    icon: Icons.history_outlined,
  ),
  ShellDestination(
    group: 'Operations',
    label: 'Alerts',
    path: RoutePaths.adminAlerts,
    icon: Icons.notification_important_outlined,
  ),
  ShellDestination(
    group: 'Simulation',
    label: 'Digital twin',
    path: RoutePaths.simulationDashboard,
    icon: Icons.play_circle_outline,
  ),
  ShellDestination(
    group: 'Simulation',
    label: 'Scenarios',
    path: RoutePaths.simulationScenarios,
    icon: Icons.route_outlined,
  ),
  ShellDestination(
    group: 'Simulation',
    label: 'Event log',
    path: RoutePaths.simulationEventLogs,
    icon: Icons.list_alt_outlined,
  ),
  ShellDestination(
    group: 'Simulation',
    label: 'Offline queue',
    path: RoutePaths.simulationOfflineQueue,
    icon: Icons.cloud_off_outlined,
  ),
  ShellDestination(
    group: 'Simulation',
    label: 'Twin settings',
    path: RoutePaths.simulationSettings,
    icon: Icons.tune_outlined,
  ),
  ShellDestination(
    group: 'Simulation',
    label: 'Sensors',
    path: RoutePaths.adminSensorHealth,
    icon: Icons.sensors_outlined,
  ),
  ShellDestination(
    group: 'Finance',
    label: 'Pricing',
    path: RoutePaths.adminPricingRules,
    icon: Icons.payments_outlined,
  ),
  ShellDestination(
    group: 'Finance',
    label: 'Transactions',
    path: RoutePaths.adminTransactions,
    icon: Icons.receipt_long_outlined,
  ),
  ShellDestination(
    group: 'Finance',
    label: 'Refunds',
    path: RoutePaths.adminRefunds,
    icon: Icons.undo_outlined,
  ),
  ShellDestination(
    group: 'Intelligence',
    label: 'Analytics',
    path: RoutePaths.adminAnalytics,
    icon: Icons.insights_outlined,
  ),
  ShellDestination(
    group: 'Intelligence',
    label: 'Forecast',
    path: RoutePaths.adminPredictionDashboard,
    icon: Icons.auto_graph_outlined,
  ),
  ShellDestination(
    group: 'Intelligence',
    label: 'Bay usage',
    path: RoutePaths.adminBayUsage,
    icon: Icons.stacked_bar_chart_rounded,
  ),
  ShellDestination(
    group: 'Intelligence',
    label: 'Reports',
    path: RoutePaths.adminReports,
    icon: Icons.description_outlined,
  ),
  ShellDestination(
    group: 'Administration',
    label: 'Users',
    path: RoutePaths.adminUsers,
    icon: Icons.group_outlined,
  ),
  ShellDestination(
    group: 'Administration',
    label: 'Roles',
    path: RoutePaths.adminRoles,
    icon: Icons.admin_panel_settings_outlined,
  ),
  ShellDestination(
    group: 'Administration',
    label: 'Settings',
    path: RoutePaths.adminSettings,
    icon: Icons.settings_outlined,
  ),
  ShellDestination(
    group: 'Administration',
    label: 'Audit log',
    path: RoutePaths.adminAuditLogs,
    icon: Icons.fact_check_outlined,
  ),
  ShellDestination(
    group: 'Administration',
    label: 'Profile',
    path: RoutePaths.adminProfile,
    icon: Icons.account_circle_outlined,
  ),
];

ShellDestination? adminDestinationFor(String location) =>
    destinationFor(destinations, location);

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    required this.location,
    this.collapsed = false,
    this.onToggle,
    this.onNavigate,
    super.key,
  });

  final String location;
  final bool collapsed;
  final VoidCallback? onToggle;
  final VoidCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    return StaffSidebar(
      items: destinations,
      location: location,
      consoleLabel: 'Admin console',
      profilePath: RoutePaths.adminProfile,
      collapsed: collapsed,
      onToggle: onToggle,
      onNavigate: onNavigate,
    );
  }
}
