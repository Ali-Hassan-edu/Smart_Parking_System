import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class SimulationOfflineQueueScreen extends StatefulWidget {
  const SimulationOfflineQueueScreen({super.key});

  @override
  State<SimulationOfflineQueueScreen> createState() =>
      _SimulationOfflineQueueScreenState();
}

class _SimulationOfflineQueueScreenState
    extends State<SimulationOfflineQueueScreen> {
  late Future<List<Map<String, dynamic>>> _bookings;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  void _refresh() {
    _bookings = staffRows(
      'bookings',
      columns:
          'reference_code, scheduled_arrival_at, vehicles(registration_number), parking_slots(code)',
      equals: {'status': 'confirmed'},
      orderBy: 'scheduled_arrival_at',
      descending: false,
      limit: 40,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Digital twin',
      title: 'Expected arrivals',
      description:
          'Confirmed reservations ordered by scheduled arrival. Open the yard to see who is actually waiting at the gate.',
      icon: Icons.schedule_outlined,
      actions: [
        FilledButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: const Text('Open live yard'),
          onPressed: () => context.go(RoutePaths.adminLiveParking),
        ),
        OutlinedButton.icon(
          onPressed: () => setState(_refresh),
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      ],
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _bookings,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminRecordState.loading(
              title: 'Loading expected arrivals…',
            );
          }
          if (snapshot.hasError) {
            return const AdminRecordState.error(
              message: 'Could not load confirmed reservations.',
            );
          }
          final rows = snapshot.data ?? const <Map<String, dynamic>>[];
          return AdminRecordSections(
            children: [
              if (rows.isEmpty)
                const AdminRecordState.empty(
                  title: 'No expected arrivals',
                  message: 'Confirmed reservations will appear here.',
                ),
              for (final row in rows)
                AdminRecordEntry(
                  key: ValueKey(row['reference_code']),
                  icon: Icons.directions_car_outlined,
                  title: _plate(row),
                  description:
                      '${_slot(row)} · ${_when(row['scheduled_arrival_at'])}',
                  details: const [AdminRecordStatus('confirmed')],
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
