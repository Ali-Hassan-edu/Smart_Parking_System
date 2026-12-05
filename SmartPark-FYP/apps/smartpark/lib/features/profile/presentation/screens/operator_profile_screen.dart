import 'package:flutter/material.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/profile/presentation/widgets/staff_profile_view.dart';

class OperatorProfileScreen extends StatelessWidget {
  const OperatorProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const StaffProfileView(
      fallbackName: 'Operator',
      scope:
          'You can open the gate, record a walk-in and complete a visit only for facilities assigned to this account.',
      permissions: [
        'Approve or refuse drivers waiting at the entry gate',
        'Verify gate passes and register walk-in vehicles',
        'Run the live yard simulation and watch sensors',
        'Validate exits and review the activity log',
      ],
      shortcuts: [
        StaffShortcut(
          Icons.dashboard_outlined,
          'Dashboard',
          'Gate queue and live yard',
          RoutePaths.operatorDashboard,
          AppColors.primary,
        ),
        StaffShortcut(
          Icons.login,
          'Pending arrivals',
          'Drivers waiting for approval',
          RoutePaths.operatorPendingArrivals,
          AppColors.reserved,
        ),
        StaffShortcut(
          Icons.receipt_long_outlined,
          'Activity log',
          'Gate and session events',
          RoutePaths.operatorActivityLogs,
          AppColors.accent,
        ),
      ],
    );
  }
}
