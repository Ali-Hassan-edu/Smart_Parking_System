import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminSensorDetailsScreen extends StatefulWidget {
  const AdminSensorDetailsScreen({this.sensorId, super.key});

  final String? sensorId;

  @override
  State<AdminSensorDetailsScreen> createState() =>
      _AdminSensorDetailsScreenState();
}

class _AdminSensorDetailsScreenState extends State<AdminSensorDetailsScreen> {
  late Future<List<dynamic>> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<dynamic>> _load() async {
    final id = widget.sensorId ?? '';
    final sensors = await staffRows(
      'virtual_sensors',
      equals: {'id': id},
      limit: 1,
    );
    if (sensors.isEmpty) {
      return [null, <Map<String, dynamic>>[], <Map<String, dynamic>>[], 30, 12];
    }
    final sensor = sensors.first;
    final events = await staffRows(
      'sensor_events',
      equals: {'device_id': sensor['device_id']},
      orderBy: 'created_at',
      limit: 30,
    );
    final health = await staffRows(
      'sensor_health_events',
      equals: {'sensor_id': id},
      orderBy: 'created_at',
      limit: 20,
    );
    final settings = await staffRows(
      'simulator_settings',
      equals: {'facility_id': sensor['facility_id']},
      limit: 1,
    );
    final heartbeat = settings.isEmpty
        ? 30
        : settings.first['demo_heartbeat_seconds'] as int? ?? 30;
    final stuckHours = settings.isEmpty
        ? 12
        : settings.first['stuck_threshold_hours'] as int? ?? 12;
    return [sensor, events, health, heartbeat, stuckHours];
  }

  Future<void> _recalibrate() async {
    final id = widget.sensorId;
    if (id == null) {
      return;
    }
    try {
      await const StaffOperations().recalibrateSensor(id);
      setState(() {
        _message =
            'Pending streak cleared. Confirmed occupancy was not changed.';
        _future = _load();
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Monitoring',
      title: 'Sensor details',
      icon: Icons.sensors_outlined,
      description:
          'Inspect the device signal, recent readings, and confirmed occupancy.',
      child: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.loading(title: 'Loading sensor…');
          }
          final sensor = snapshot.data![0] as Map<String, dynamic>?;
          if (sensor == null) {
            return const AdminRecordState.empty(title: 'Sensor not found');
          }
          final events = snapshot.data![1] as List<Map<String, dynamic>>;
          final health = snapshot.data![2] as List<Map<String, dynamic>>;
          final heartbeatSeconds = snapshot.data![3] as int;
          final stuckHours = snapshot.data![4] as int;
          final heartbeatAt = DateTime.tryParse(
            '${sensor['last_heartbeat_at']}',
          );
          final readingAt = DateTime.tryParse('${sensor['last_reading_at']}');
          final offline =
              heartbeatAt == null ||
              DateTime.now().difference(heartbeatAt).inSeconds >
                  heartbeatSeconds * 3;
          final stuck =
              sensor['confirmed_occupancy'] == 'occupied' &&
              readingAt != null &&
              DateTime.now().difference(readingAt) >
                  Duration(hours: stuckHours);
          final heartbeats = events
              .where((event) => event['event_type'] == 'heartbeat')
              .toList();
          final readings = events
              .where((event) => event['event_type'] != 'heartbeat')
              .toList();
          return AdminRecordSections(
            children: [
              AdminRecordEntry(
                title: '${sensor['device_id'] ?? 'Sensor'}',
                icon: Icons.sensors_outlined,
                description: offline
                    ? 'No heartbeat in the last ${heartbeatSeconds * 3} seconds.'
                    : 'Heartbeat is within the expected window.',
                details: [AdminRecordStatus(sensor['health_status'])],
              ),
              AdminRecordPanel(
                title: 'Occupancy signal',
                description: stuck
                    ? 'Occupied reading has not changed for $stuckHours hours.'
                    : 'No stuck-occupancy condition detected.',
                child: AdminRecordFacts([
                  (
                    'Confirmed occupancy',
                    adminRecordLabel(sensor['confirmed_occupancy']),
                  ),
                  (
                    'Pending occupancy',
                    adminRecordLabel(sensor['pending_occupancy'] ?? 'none'),
                  ),
                  ('Pending readings', '${sensor['pending_count'] ?? '—'}'),
                  (
                    'Last raw reading',
                    '${sensor['last_raw_reading'] ?? 'None'}',
                  ),
                ]),
              ),
              AdminRecordPanel(
                title: 'Calibration',
                description:
                    'Clear the pending reading streak. Confirmed occupancy will not change.',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.sm,
                  children: [
                    if (_message != null)
                      Semantics(liveRegion: true, child: Text(_message!)),
                    FilledButton.icon(
                      onPressed: _recalibrate,
                      icon: const Icon(Icons.tune),
                      label: const Text('Recalibrate'),
                    ),
                  ],
                ),
              ),
              AdminRecordPanel(
                title: 'Recent heartbeats',
                child: AdminRecordSections(
                  children: [
                    if (heartbeats.isEmpty)
                      const Text('No recent heartbeat events.'),
                    for (final event in heartbeats.take(8))
                      Text(adminRecordDate(event['occurred_at'])),
                  ],
                ),
              ),
              AdminRecordPanel(
                title: 'Raw readings',
                child: AdminRecordSections(
                  children: [
                    if (readings.isEmpty) const Text('No recent raw readings.'),
                    for (final event in readings.take(8))
                      AdminRecordEntry(
                        title: adminRecordLabel(event['event_type']),
                        description: '${event['payload'] ?? '—'}',
                      ),
                  ],
                ),
              ),
              AdminRecordPanel(
                title: 'Health notes',
                child: AdminRecordSections(
                  children: [
                    if (health.isEmpty) const Text('No health notes recorded.'),
                    for (final note in health)
                      AdminRecordEntry(
                        title: adminRecordDate(note['created_at']),
                        description: '${note['note'] ?? '—'}',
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
