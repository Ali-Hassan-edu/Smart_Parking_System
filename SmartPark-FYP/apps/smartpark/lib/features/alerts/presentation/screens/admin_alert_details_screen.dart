import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminAlertDetailsScreen extends StatefulWidget {
  const AdminAlertDetailsScreen({this.alertId, super.key});

  final String? alertId;

  @override
  State<AdminAlertDetailsScreen> createState() => _AdminAlertDetailsScreenState();
}

class _AdminAlertDetailsScreenState extends State<AdminAlertDetailsScreen> {
  late Future<Map<String, dynamic>?> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = widget.alertId == null ? Future.value(null) : staffOne('alerts', widget.alertId!);
  }

  Future<void> _set(String status) async {
    final id = widget.alertId;
    if (id == null) {
      return;
    }
    try {
      await const StaffOperations().updateAlert(alertId: id, status: status);
      setState(() {
        _message = status == 'resolved' ? 'Alert resolved.' : 'Alert acknowledged.';
        _future = staffOne('alerts', id);
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Alert details')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _future,
        builder: (context, snapshot) {
          final row = snapshot.data;
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (row == null) {
            return const Center(child: Text('Alert not found.'));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('${row['severity']} · ${row['kind']}', style: Theme.of(context).textTheme.titleLarge),
              Text('${row['message']}'),
              Text('Status ${row['status']}'),
              Text('Opened ${row['created_at']}'),
              Text('Resolved ${row['resolved_at'] ?? 'not resolved'}'),
              if (_message != null) Text(_message!),
              const SizedBox(height: AppSpacing.md),
              if (row['status'] == 'open')
                PrimaryButton(label: 'Acknowledge', onPressed: () => _set('acknowledged')),
              if (row['status'] != 'resolved') ...[
                const SizedBox(height: AppSpacing.sm),
                PrimaryButton(label: 'Resolve', onPressed: () => _set('resolved')),
              ],
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => context.go(RoutePaths.adminSensorHealth),
                child: const Text('Open sensors'),
              ),
            ],
          );
        },
      ),
    );
  }
}