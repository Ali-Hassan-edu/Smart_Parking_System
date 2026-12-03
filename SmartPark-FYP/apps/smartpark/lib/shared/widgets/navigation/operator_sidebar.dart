import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_logo.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

const destinations = <ShellDestination>[
  ShellDestination(group: 'Overview', label: 'Dashboard', path: RoutePaths.operatorDashboard, icon: Icons.dashboard_outlined),
  ShellDestination(group: 'Overview', label: 'Live map', path: RoutePaths.operatorLiveParking, icon: Icons.map_outlined),
  ShellDestination(group: 'Arrivals', label: 'Pending arrivals', path: RoutePaths.operatorPendingArrivals, icon: Icons.login),
  ShellDestination(group: 'Arrivals', label: 'Verify ticket', path: RoutePaths.operatorVerifyTicket, icon: Icons.qr_code_scanner),
  ShellDestination(group: 'Arrivals', label: 'Walk-in', path: RoutePaths.operatorWalkInRegistration, icon: Icons.directions_car_outlined),
  ShellDestination(group: 'Sessions', label: 'Active sessions', path: RoutePaths.operatorActiveSessions, icon: Icons.timer_outlined),
  ShellDestination(group: 'Sessions', label: 'Entry gate', path: RoutePaths.operatorGateControl, icon: Icons.sensor_door_outlined),
  ShellDestination(group: 'Sessions', label: 'Exit check', path: RoutePaths.operatorExitValidation, icon: Icons.logout),
  ShellDestination(group: 'Monitoring', label: 'Simulator', path: RoutePaths.operatorSimulator, icon: Icons.play_circle_outline),
  ShellDestination(group: 'Monitoring', label: 'Alerts', path: RoutePaths.operatorSensorAlerts, icon: Icons.notification_important_outlined),
  ShellDestination(group: 'Monitoring', label: 'Logs', path: RoutePaths.operatorActivityLogs, icon: Icons.receipt_long_outlined),
  ShellDestination(group: 'Account', label: 'Profile', path: RoutePaths.operatorProfile, icon: Icons.person_outline),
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
              color: AppColors.onPrimary,
              onPressed: onToggle,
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
                selected: location.startsWith(destinations[index].path),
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
