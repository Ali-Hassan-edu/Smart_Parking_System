import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';

class OperatorFeedApi {
  const OperatorFeedApi();

  Future<List<Map<String, dynamic>>> activeSessions(String facilityId) {
    return SupabaseGateway.guard(() async {
      return await SupabaseGateway.requireClient()
          .from('parking_sessions')
          .select(
            'id, phase, slot_id, booking_id, parking_slots(code), payments(status)',
          )
          .eq('facility_id', facilityId)
          .neq('phase', 'completed')
          .order('started_at')
          .order('id')
          .limit(100);
    });
  }

  Future<List<Map<String, dynamic>>> bookings({bool confirmedOnly = false}) {
    return SupabaseGateway.guard(() async {
      final rows =
          await SupabaseGateway.requireClient().rpc(
                'staff_booking_feed',
                params: {'p_confirmed_only': confirmedOnly},
              )
              as List;
      return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
    });
  }

  Future<
    ({List<Map<String, dynamic>> gates, List<Map<String, dynamic>> sensors})
  >
  events() async {
    final (gates, sensors) = await (
      staffRows(
        'gate_events',
        columns: 'id, direction, outcome, created_at, facilities(name)',
        orderBy: 'created_at',
        limit: 40,
      ),
      staffRows(
        'sensor_events',
        columns: 'id, event_type, device_id, occurred_at, facilities(name)',
        orderBy: 'occurred_at',
        limit: 40,
      ),
    ).wait;
    return (gates: gates, sensors: sensors);
  }
}
