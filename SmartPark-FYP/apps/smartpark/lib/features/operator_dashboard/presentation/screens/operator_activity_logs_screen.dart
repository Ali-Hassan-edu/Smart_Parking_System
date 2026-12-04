import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorActivityLogsScreen extends StatelessWidget {
  const OperatorActivityLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Operational logs')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: Future.wait([
          staffRows('gate_events', columns: 'direction, outcome, created_at', orderBy: 'created_at', limit: 40),
          staffRows('sensor_events', columns: 'event_type, device_id, occurred_at', orderBy: 'created_at', limit: 40),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Gate events', style: TextStyle(fontWeight: FontWeight.w700)),
              for (final row in snapshot.data![0])
                ListTile(
                  title: Text('${row['direction']} · ${row['outcome']}'),
                  subtitle: Text(_when(row['created_at'])),
                ),
              const Text('Sensor events', style: TextStyle(fontWeight: FontWeight.w700)),
              for (final row in snapshot.data![1])
                ListTile(
                  title: Text('${row['event_type']} · ${row['device_id']}'),
                  subtitle: Text(_when(row['occurred_at'])),
                ),
            ],
          );
        },
      ),
    );
  }
}

String _when(Object? value) {
  final parsed = DateTime.tryParse('$value');
  if (parsed == null) {
    return '';
  }
  return '${DateTimeUtils.formatDate(parsed)} ${DateTimeUtils.formatTime(parsed)}';
}