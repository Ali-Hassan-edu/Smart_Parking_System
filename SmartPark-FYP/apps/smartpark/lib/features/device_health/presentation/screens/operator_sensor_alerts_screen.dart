import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorSensorAlertsScreen extends StatefulWidget {
  const OperatorSensorAlertsScreen({super.key});

  @override
  State<OperatorSensorAlertsScreen> createState() => _OperatorSensorAlertsScreenState();
}

class _OperatorSensorAlertsScreenState extends State<OperatorSensorAlertsScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = staffRows('alerts', orderBy: 'created_at');
  }

  Future<void> _set(String id, String status) async {
    try {
      await const StaffOperations().updateAlert(alertId: id, status: status);
      setState(() {
        _message = status == 'resolved' ? 'Alert resolved.' : 'Alert acknowledged.';
        _future = staffRows('alerts', orderBy: 'created_at');
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Sensor alerts')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Alerts are limited to facilities assigned to this operator.'),
              if (_message != null) Text(_message!),
              for (final row in snapshot.data!)
                ListTile(
                  title: Text('${row['severity']} · ${row['kind']} · ${row['status']}'),
                  subtitle: Text('${row['message']}'),
                  trailing: row['status'] == 'resolved'
                      ? null
                      : TextButton(
                          onPressed: () => _set('${row['id']}', row['status'] == 'open' ? 'acknowledged' : 'resolved'),
                          child: Text(row['status'] == 'open' ? 'Acknowledge' : 'Resolve'),
                        ),
                ),
            ],
          );
        },
      ),
    );
  }
}