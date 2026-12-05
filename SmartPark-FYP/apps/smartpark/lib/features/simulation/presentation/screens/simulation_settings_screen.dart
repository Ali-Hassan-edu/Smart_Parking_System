import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class SimulationSettingsScreen extends StatelessWidget {
  const SimulationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Digital twin',
      title: 'Yard controls',
      icon: Icons.tune_outlined,
      description:
          'Simulation controls apply to the open yard. They are not saved as facility settings.',
      actions: [
        FilledButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: const Text('Open digital twin'),
          onPressed: () => context.go(RoutePaths.simulationDashboard),
        ),
      ],
      child: const AdminRecordSections(
        children: [
          AdminRecordPanel(
            title: 'Playback and gate controls',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  'Pause or resume the yard and change vehicle speed on the digital twin.',
                ),
                Text(
                  'Auto-approval applies only to valid passes. Entries and exits are confirmed by the server.',
                ),
              ],
            ),
          ),
          AdminRecordPanel(
            title: 'Test vehicles',
            child: Text(
              'Use Gate tests to run five or ten vehicles or clear the test queue. Test actions only affect fixture bookings whose references start with FIX-.',
            ),
          ),
          AdminRecordPanel(
            title: 'Facility timing',
            child: Text(
              'Use Console settings to change stored heartbeat or stuck occupancy thresholds for a facility.',
            ),
          ),
        ],
      ),
    );
  }
}
