import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminParkingSessionsScreen extends StatelessWidget {
  const AdminParkingSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Parking sessions',
      adminSection: 'Parking operations',
      adminIcon: Icons.timelapse_outlined,
      subtitle: 'Review session phases, parking times, and quoted charges.',
      columns: const [
        'phase',
        'started_at',
        'parked_at',
        'quoted_amount_minor',
      ],
      onOpen: (row) => context.go(
        RoutePaths.adminSessionDetails.replaceFirst(
          ':sessionId',
          '${row['id']}',
        ),
      ),
      load: () => staffRows(
        'parking_sessions',
        columns: 'id, phase, started_at, parked_at, quoted_amount_minor',
        orderBy: 'started_at',
      ),
    );
  }
}
