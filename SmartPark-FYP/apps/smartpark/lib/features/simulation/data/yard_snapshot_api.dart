import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';

typedef YardSnapshot = ({
  List<Map<String, dynamic>> requests,
  List<Map<String, dynamic>> sessions,
});

final yardSnapshotApiProvider = Provider<YardSnapshotApi>(
  (_) => const YardSnapshotApi(),
);

class YardSnapshotApi {
  const YardSnapshotApi();

  Future<YardSnapshot> load(String facilityId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final requests = await client
          .from('entry_requests')
          .select(
            'id, booking_id, is_test, bookings(reference_code, vehicles(registration_number, vehicle_type), parking_slots(code))',
          )
          .eq('status', 'waiting')
          .eq('facility_id', facilityId)
          .order('requested_at', ascending: true)
          .order('id', ascending: true);
      final sessions = await client
          .from('parking_sessions')
          .select(
            'id, phase, booking_id, parking_slots(code), bookings(reference_code, is_test, vehicles(registration_number, vehicle_type))',
          )
          .neq('phase', 'completed')
          .eq('facility_id', facilityId)
          .order('created_at', ascending: true)
          .order('id', ascending: true);
      return (requests: requests, sessions: sessions);
    });
  }
}
