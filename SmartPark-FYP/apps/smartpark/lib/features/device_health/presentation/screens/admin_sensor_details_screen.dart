import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminSensorDetailsScreen extends StatefulWidget {
  const AdminSensorDetailsScreen({this.sensorId, super.key});

  final String? sensorId;

  @override
  State<AdminSensorDetailsScreen> createState() => _AdminSensorDetailsScreenState();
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
    final sensors = await staffRows('virtual_sensors', equals: {'id': id}, limit: 1);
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
    final heartbeat = settings.isEmpty ? 30 : settings.first['demo_heartbeat_seconds'] as int? ?? 30;
    final stuckHours = settings.isEmpty ? 12 : settings.first['stuck_threshold_hours'] as int? ?? 12;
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
        _message = 'Pending streak cleared. Confirmed occupancy was not changed.';
        _future = _load();
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Sensor details')),
      body: FutureBuilder<List<dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final sensor = snapshot.data![0] as Map<String, dynamic>?;
          if (sensor == null) {
            return const Center(child: Text('Sensor not found.'));
          }
          final events = snapshot.data![1] as List<Map<String, dynamic>>;
          final health = snapshot.data![2] as List<Map<String, dynamic>>;
          final heartbeatSeconds = snapshot.data![3] as int;
          final stuckHours = snapshot.data![4] as int;
          final heartbeatAt = DateTime.tryParse('${sensor['last_heartbeat_at']}');
          final readingAt = DateTime.tryParse('${sensor['last_reading_at']}');
          final offline = heartbeatAt == null || DateTime.now().difference(heartbeatAt).inSeconds > heartbeatSeconds * 3;
          final stuck = sensor['confirmed_occupancy'] == 'occupied' &&
              readingAt != null &&
              DateTime.now().difference(readingAt) > Duration(hours: stuckHours);
          final heartbeats = events.where((event) => event['event_type'] == 'heartbeat').toList();
          final readings = events.where((event) => event['event_type'] != 'heartbeat').toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('${sensor['device_id']}', style: Theme.of(context).textTheme.titleLarge),
              Text('Health ${sensor['health_status']} · confirmed ${sensor['confirmed_occupancy']}'),
              Text('Pending ${sensor['pending_occupancy'] ?? 'none'} × ${sensor['pending_count']}'),
              Text(offline ? 'Heartbeat is older than ${heartbeatSeconds * 3} seconds.' : 'Heartbeat is inside the expected window.'),
              Text(stuck ? 'Occupied reading has not changed for $stuckHours hours.' : 'No stuck-occupancy condition.'),
              Text('Last raw reading ${sensor['last_raw_reading'] ?? 'none'}'),
              if (_message != null) Text(_message!),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: 'Recalibrate', onPressed: _recalibrate),
              const SizedBox(height: AppSpacing.md),
              const Text('Heartbeats', style: TextStyle(fontWeight: FontWeight.w700)),
              if (heartbeats.isEmpty) const Text('No heartbeat events in the latest records.'),
              for (final event in heartbeats.take(8)) Text('${event['occurred_at']}'),
              const SizedBox(height: AppSpacing.md),
              const Text('Raw readings', style: TextStyle(fontWeight: FontWeight.w700)),
              for (final event in readings.take(8))
                Text('${event['event_type']} · ${event['payload']}'),
              const SizedBox(height: AppSpacing.md),
              const Text('Health notes', style: TextStyle(fontWeight: FontWeight.w700)),
              for (final note in health) Text('${note['created_at']} · ${note['note']}'),
            ],
          );
        },
      ),
    );
  }
}