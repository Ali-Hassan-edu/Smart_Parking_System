import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  String _severity = 'all';
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = staffRows('alerts', orderBy: 'created_at');
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Monitoring',
      title: 'Alerts',
      icon: Icons.notifications_active_outlined,
      description: 'Review operational alerts and filter by severity.',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.loading(title: 'Loading alerts…');
          }
          final rows = snapshot.data!
              .where(
                (row) => _severity == 'all' || row['severity'] == _severity,
              )
              .toList();
          return AdminRecordSections(
            children: [
              AdminRecordPanel(
                title: 'Severity',
                child: AdminRecordFilters(
                  values: const ['all', 'info', 'warning', 'critical'],
                  selected: _severity,
                  onChanged: (severity) => setState(() => _severity = severity),
                ),
              ),
              Text(
                '${rows.length} ${rows.length == 1 ? 'alert' : 'alerts'}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (rows.isEmpty)
                const AdminRecordState.empty(
                  title: 'No alerts match this filter',
                ),
              for (final row in rows)
                AdminRecordEntry(
                  key: ValueKey(row['id']),
                  icon: Icons.notification_important_outlined,
                  title: adminRecordLabel(row['kind']),
                  description: '${row['message'] ?? ''}',
                  details: [
                    AdminRecordStatus(row['severity']),
                    AdminRecordStatus(row['status']),
                    Text(adminRecordDate(row['created_at'])),
                  ],
                  onTap: () => context.go(
                    RoutePaths.adminAlertDetails.replaceFirst(
                      ':alertId',
                      '${row['id']}',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
