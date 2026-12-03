import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminSensorHealthScreen extends StatelessWidget {
  const AdminSensorHealthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Sensor health',
      subtitle: 'An offline sensor does not change confirmed occupancy by itself.',
      columns: const ['device_id', 'health_status', 'confirmed_occupancy', 'pending_count', 'last_heartbeat_at'],
      onOpen: (row) => context.go(
        RoutePaths.adminSensorDetails.replaceFirst(':sensorId', '${row['id']}'),
      ),
      load: () => staffRows(
        'virtual_sensors',
        columns: 'id, device_id, health_status, confirmed_occupancy, pending_count, last_heartbeat_at',
      ),
    );
  }
}
