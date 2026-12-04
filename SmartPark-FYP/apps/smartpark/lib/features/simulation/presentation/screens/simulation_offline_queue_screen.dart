import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class SimulationOfflineQueueScreen extends StatelessWidget {
  const SimulationOfflineQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Waiting vehicles')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: staffRows(
          'bookings',
          columns: 'reference_code, scheduled_arrival_at, vehicles(registration_number), parking_slots(code)',
          equals: {'status': 'confirmed'},
          orderBy: 'scheduled_arrival_at',
          descending: false,
          limit: 40,
        ),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final rows = snapshot.data ?? const <Map<String, dynamic>>[];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('These confirmed bookings are waiting for the gate. The yard authorizes them one at a time.'),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: 'Open the yard',
                icon: Icons.play_circle_outline,
                onPressed: () => context.go(RoutePaths.adminLiveParking),
              ),
              const SizedBox(height: AppSpacing.md),
              if (rows.isEmpty) const Text('No vehicle is waiting.'),
              for (final row in rows)
                ListTile(
                  title: Text(_plate(row)),
                  subtitle: Text('${_slot(row)} · ${_when(row['scheduled_arrival_at'])}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

String _plate(Map<String, dynamic> row) {
  final vehicle = row['vehicles'];
  if (vehicle is Map && vehicle['registration_number'] != null) {
    return '${vehicle['registration_number']}';
  }
  return '${row['reference_code']}';
}

String _slot(Map<String, dynamic> row) {
  final slot = row['parking_slots'];
  if (slot is Map && slot['code'] != null) {
    return '${slot['code']}';
  }
  return 'Bay not loaded';
}

String _when(Object? value) {
  final parsed = DateTime.tryParse('$value');
  if (parsed == null) {
    return '';
  }
  return '${DateTimeUtils.formatDate(parsed)} ${DateTimeUtils.formatTime(parsed)}';
}
