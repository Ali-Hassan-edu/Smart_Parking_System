import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminAlertDetailsScreen extends StatefulWidget {
  const AdminAlertDetailsScreen({this.alertId, super.key});

  final String? alertId;

  @override
  State<AdminAlertDetailsScreen> createState() =>
      _AdminAlertDetailsScreenState();
}

class _AdminAlertDetailsScreenState extends State<AdminAlertDetailsScreen> {
  late Future<Map<String, dynamic>?> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = widget.alertId == null
        ? Future.value(null)
        : staffOne('alerts', widget.alertId!);
  }

  Future<void> _set(String status) async {
    final id = widget.alertId;
    if (id == null) {
      return;
    }
    try {
      await const StaffOperations().updateAlert(alertId: id, status: status);
      setState(() {
        _message = status == 'resolved'
            ? 'Alert resolved.'
            : 'Alert acknowledged.';
        _future = staffOne('alerts', id);
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Monitoring',
      title: 'Alert details',
      icon: Icons.notifications_active_outlined,
      description: 'Review the alert and record how it was handled.',
      child: FutureBuilder<Map<String, dynamic>?>(
        future: _future,
        builder: (context, snapshot) {
          final row = snapshot.data;
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminRecordState.loading(title: 'Loading alert…');
          }
          if (row == null) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.empty(title: 'Alert not found');
          }
          return AdminRecordSections(
            children: [
              AdminRecordEntry(
                title: adminRecordLabel(row['kind']),
                icon: Icons.notification_important_outlined,
                description: '${row['message'] ?? ''}',
                details: [
                  AdminRecordStatus(row['severity']),
                  AdminRecordStatus(row['status']),
                ],
              ),
              AdminRecordPanel(
                title: 'Alert timeline',
                child: AdminRecordFacts([
                  ('Opened', adminRecordDate(row['created_at'])),
                  (
                    'Resolved',
                    adminRecordDate(
                      row['resolved_at'],
                      missing: 'Not resolved',
                    ),
                  ),
                ]),
              ),
              AdminRecordPanel(
                title: 'Alert actions',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    if (_message != null)
                      Semantics(liveRegion: true, child: Text(_message!)),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [
                        if (row['status'] == 'open')
                          FilledButton.tonal(
                            onPressed: () => _set('acknowledged'),
                            child: const Text('Acknowledge'),
                          ),
                        if (row['status'] != 'resolved')
                          FilledButton(
                            onPressed: () => _set('resolved'),
                            child: const Text('Resolve'),
                          ),
                        OutlinedButton.icon(
                          onPressed: () =>
                              context.go(RoutePaths.adminSensorHealth),
                          icon: const Icon(Icons.sensors_outlined),
                          label: const Text('Open sensors'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
