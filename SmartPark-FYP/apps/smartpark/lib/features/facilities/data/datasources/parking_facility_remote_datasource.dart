import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/facilities/data/models/parking_facility_model.dart';

class ParkingFacilityRemoteDataSource {
  const ParkingFacilityRemoteDataSource();

  Future<List<ParkingFacilityModel>> fetchAll() {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final rows = await client
          .from('facilities')
          .select('id, name, address, status, created_at, updated_at')
          .order('name');
      final slots = await client.from('parking_slots').select('facility_id');
      final counts = <String, int>{};
      for (final slot in slots) {
        final id = '${slot['facility_id']}';
        counts[id] = (counts[id] ?? 0) + 1;
      }
      return [
        for (final row in rows)
          ParkingFacilityModel.fromApi({
            'id': row['id'],
            'name': row['name'],
            'address': row['address'],
            'totalSlots': counts['${row['id']}'] ?? 0,
            'isActive': row['status'] != 'disabled',
            'createdAt': row['created_at'],
            'updatedAt': row['updated_at'],
          }),
      ];
    });
  }

  Future<ParkingFacilityModel> fetchOne(String facilityId) async {
    final facilities = await fetchAll();
    return facilities.firstWhere((facility) => facility.id == facilityId);
  }
}
