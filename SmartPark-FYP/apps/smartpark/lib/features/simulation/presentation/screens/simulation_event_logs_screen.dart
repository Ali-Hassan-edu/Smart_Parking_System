import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class SimulationEventLogsScreen extends StatelessWidget {
  const SimulationEventLogsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Event logs')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: Future.wait([
          staffRows('gate_events', columns: 'direction, outcome, created_at', orderBy: 'created_at', limit: 40),
          staffRows('sensor_events', columns: 'event_type, device_id, occurred_at', orderBy: 'occurred_at', limit: 40),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final gates = snapshot.data![0];
          final sensors = snapshot.data![1];
          if (gates.isEmpty && sensors.isEmpty) {
            return const Center(child: Text('No gate or sensor events yet.'));
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Gate', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
              if (gates.isEmpty) const ListTile(title: Text('No gate events yet.')),
              for (final row in gates)
                ListTile(
                  title: Text('${row['direction']} · ${row['outcome']}'),
                  subtitle: Text(_when(row['created_at'])),
                ),
              const SizedBox(height: AppSpacing.md),
              const Text('Sensors', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.primary)),
              if (sensors.isEmpty) const ListTile(title: Text('No sensor events yet.')),
              for (final row in sensors)
                ListTile(
                  title: Text('${row['device_id']} · ${row['event_type']}'),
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
