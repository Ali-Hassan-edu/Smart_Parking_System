import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_logo.dart';

const destinations = <ShellDestination>[
  ShellDestination(group: 'Overview', label: 'Dashboard', path: RoutePaths.adminDashboard, icon: Icons.dashboard_outlined),
  ShellDestination(group: 'Overview', label: 'Live map', path: RoutePaths.adminLiveParking, icon: Icons.map_outlined),
  ShellDestination(group: 'Infrastructure', label: 'Facilities', path: RoutePaths.adminFacilities, icon: Icons.apartment_outlined),
  ShellDestination(group: 'Infrastructure', label: 'Floors', path: RoutePaths.adminFloors, icon: Icons.layers_outlined),
  ShellDestination(group: 'Infrastructure', label: 'Zones', path: RoutePaths.adminZones, icon: Icons.account_tree_outlined),
  ShellDestination(group: 'Infrastructure', label: 'Bays', path: RoutePaths.adminParkingSlots, icon: Icons.grid_view_outlined),
  ShellDestination(group: 'Infrastructure', label: 'Layout', path: RoutePaths.adminLayoutEditor, icon: Icons.dashboard_customize_outlined),
  ShellDestination(group: 'Operations', label: 'Reservations', path: RoutePaths.adminReservations, icon: Icons.event_available_outlined),
  ShellDestination(group: 'Operations', label: 'Calendar', path: RoutePaths.adminBookingCalendar, icon: Icons.calendar_month_outlined),
  ShellDestination(group: 'Operations', label: 'Sessions', path: RoutePaths.adminParkingSessions, icon: Icons.timer_outlined),
  ShellDestination(group: 'Operations', label: 'Gates', path: RoutePaths.adminGateControl, icon: Icons.sensor_door_outlined),
  ShellDestination(group: 'Operations', label: 'Alerts', path: RoutePaths.adminAlerts, icon: Icons.notification_important_outlined),
  ShellDestination(group: 'Simulation', label: 'Digital twin', path: RoutePaths.simulationDashboard, icon: Icons.play_circle_outline),
  ShellDestination(group: 'Simulation', label: 'Sensors', path: RoutePaths.adminSensorHealth, icon: Icons.sensors_outlined),
  ShellDestination(group: 'Finance', label: 'Pricing', path: RoutePaths.adminPricingRules, icon: Icons.payments_outlined),
  ShellDestination(group: 'Finance', label: 'Transactions', path: RoutePaths.adminTransactions, icon: Icons.receipt_long_outlined),
  ShellDestination(group: 'Finance', label: 'Refunds', path: RoutePaths.adminRefunds, icon: Icons.undo_outlined),
  ShellDestination(group: 'Intelligence', label: 'Analytics', path: RoutePaths.adminAnalytics, icon: Icons.insights_outlined),
  ShellDestination(group: 'Intelligence', label: 'Forecast', path: RoutePaths.adminPredictionDashboard, icon: Icons.auto_graph_outlined),
  ShellDestination(group: 'Intelligence', label: 'Reports', path: RoutePaths.adminReports, icon: Icons.description_outlined),
  ShellDestination(group: 'Administration', label: 'Users', path: RoutePaths.adminUsers, icon: Icons.group_outlined),
  ShellDestination(group: 'Administration', label: 'Roles', path: RoutePaths.adminRoles, icon: Icons.admin_panel_settings_outlined),
  ShellDestination(group: 'Administration', label: 'Settings', path: RoutePaths.adminSettings, icon: Icons.settings_outlined),
];

class AdminSidebar extends StatelessWidget {
  const AdminSidebar({this.collapsed = false, this.onToggle, super.key});

  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final matchLength = destinations
        .where((item) => location == item.path || location.startsWith('${item.path}/'))
        .fold<int>(0, (best, item) => item.path.length > best ? item.path.length : best);
    final width = collapsed
        ? AppDimensions.sidebarCollapsedWidth
        : AppDimensions.sidebarWidth;
    return SizedBox(
      width: width,
      child: Material(
        color: AppColors.primary,
        child: ListView(
          children: [
            if (!collapsed)
              const Padding(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: SmartParkLogo(onDark: true),
              ),
            IconButton(
              tooltip: collapsed ? 'Expand' : 'Collapse',
              onPressed: onToggle,
              color: AppColors.onPrimary,
              icon: Icon(collapsed ? Icons.chevron_right : Icons.chevron_left),
            ),
            for (var index = 0; index < destinations.length; index++) ...[
              if (!collapsed && (index == 0 || destinations[index].group != destinations[index - 1].group))
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(
                    destinations[index].group.toUpperCase(),
                    style: const TextStyle(color: AppColors.secondaryContainer, fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.8),
                  ),
                ),
              ListTile(
                selected: destinations[index].path.length == matchLength &&
                    (location == destinations[index].path || location.startsWith('${destinations[index].path}/')),
                selectedTileColor: AppColors.secondary,
                iconColor: AppColors.onPrimary,
                textColor: AppColors.onPrimary,
                leading: Icon(destinations[index].icon),
                title: collapsed ? null : Text(destinations[index].label),
                onTap: () => context.go(destinations[index].path),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
