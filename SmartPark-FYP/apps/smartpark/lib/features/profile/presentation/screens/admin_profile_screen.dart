import 'package:flutter/material.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/profile/presentation/widgets/staff_profile_view.dart';

class AdminProfileScreen extends StatelessWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StaffProfileView(
      fallbackName: 'Administrator',
      scope:
          'This account manages facilities, pricing, staff and reports. Gate actions stay with the operator on duty.',
      permissions: [
        'Create and edit facilities, floors, zones and bays',
        'Manage users, roles and pricing rules',
        'Review reservations, sessions, refunds and audit logs',
        'Export bay usage and operations reports',
      ],
      shortcuts: [
        StaffShortcut(
          Icons.stacked_bar_chart_rounded,
          'Bay usage',
          'Busiest and most available bays',
          RoutePaths.adminBayUsage,
          AppColors.accent,
        ),
        StaffShortcut(
          Icons.settings_outlined,
          'Console settings',
          'Sensor timing and parking rules',
          RoutePaths.adminSettings,
          AppColors.primary,
        ),
        StaffShortcut(
          Icons.fact_check_outlined,
          'Audit log',
          'Every staff action, newest first',
          RoutePaths.adminAuditLogs,
          AppColors.specialSlot,
        ),
      ],
    );
  }
}
