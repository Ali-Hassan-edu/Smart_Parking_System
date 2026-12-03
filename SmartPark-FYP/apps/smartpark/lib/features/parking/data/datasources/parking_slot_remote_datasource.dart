import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/parking/data/models/parking_slot_model.dart';

class ParkingSlotRemoteDataSource {
  const ParkingSlotRemoteDataSource();

  Future<List<ParkingSlotModel>> fetchAll() {
    return fetchForFacility('');
  }

  Future<List<ParkingSlotModel>> fetchForFacility(String facilityId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      var query = client.from('slot_board').select();
      if (facilityId.isNotEmpty) {
        query = query.eq('facility_id', facilityId);
      }
      final rows = await query.order('code');
      return [for (final row in rows) _model(row)];
    });
  }

  Future<ParkingSlotModel> fetchOne(String slotId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final row = await client
          .from('slot_board')
          .select()
          .eq('id', slotId)
          .single();
      return _model(row);
    });
  }

  Future<ParkingSlotModel> updateOperational(
    String slotId,
    String operationalAvailability,
  ) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      await client
          .from('parking_slots')
          .update({'operational_availability': operationalAvailability})
          .eq('id', slotId);
      return fetchOne(slotId);
    });
  }

  ParkingSlotModel _model(Map<String, dynamic> row) {
    final operational = '${row['operational_availability'] ?? 'available'}';
    final reserved = row['currently_reserved'] == true;
    return ParkingSlotModel.fromApi({
      'id': row['id'],
      'facilityId': row['facility_id'],
      'floorId': row['floor_id'],
      'zoneId': row['zone_id'],
      'code': row['code'],
      'slotType': row['slot_type'],
      'reservationAvailability': operational == 'out_of_service'
          ? 'outOfService'
          : reserved
          ? 'reserved'
          : 'available',
      'physicalOccupancy': row['physical_occupancy'],
      'sensorHealth': row['health_status'] ?? 'unknown',
      'operationalAvailability': operational,
      'geometry': row['geometry'],
      'createdAt': row['updated_at'],
      'updatedAt': row['updated_at'],
    });
  }
}
