import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminAuditLogsScreen extends StatelessWidget {
  const AdminAuditLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Audit logs',
      adminSection: 'Administration',
      adminIcon: Icons.fact_check_outlined,
      subtitle: 'Review recorded actions and the records they affected.',
      columns: const ['action', 'entity', 'created_at'],
      load: () => staffRows('audit_logs', orderBy: 'created_at'),
    );
  }
}
