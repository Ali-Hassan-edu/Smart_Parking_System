import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminGateLogsScreen extends StatelessWidget {
  const AdminGateLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Gate logs',
      adminSection: 'Parking operations',
      adminIcon: Icons.door_sliding_outlined,
      subtitle: 'Review recorded entry and exit decisions.',
      columns: const ['direction', 'outcome', 'created_at', 'booking_id'],
      load: () => staffRows('gate_events', orderBy: 'created_at'),
    );
  }
}
