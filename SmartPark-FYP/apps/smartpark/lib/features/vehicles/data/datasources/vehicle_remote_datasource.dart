import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/vehicles/data/models/vehicle_model.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';

class VehicleRemoteDataSource {
  const VehicleRemoteDataSource();

  Future<List<VehicleModel>> fetchAll() {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final rows = await client
          .from('vehicles')
          .select()
          .isFilter('archived_at', null)
          .order('created_at');
      return [for (final row in rows) _model(row)];
    });
  }

  Future<VehicleModel> create(Vehicle vehicle) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        throw ApiException(
          message: 'Sign in to continue.',
          code: 'UNAUTHENTICATED',
        );
      }
      if (vehicle.isDefault) {
        await client
            .from('vehicles')
            .update({'is_default': false})
            .eq('user_id', userId);
      }
      final row = await client
          .from('vehicles')
          .insert({
            'user_id': userId,
            'registration_number': vehicle.plateNumber.toUpperCase(),
            'vehicle_type': vehicle.type.name,
            'make': vehicle.make,
            'model': vehicle.modelName,
            'color': vehicle.color,
            'nickname': vehicle.nickname ?? '',
            'is_default': vehicle.isDefault,
          })
          .select()
          .single();
      return _model(row);
    });
  }

  Future<VehicleModel> update(Vehicle vehicle) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        throw ApiException(
          message: 'Sign in to continue.',
          code: 'UNAUTHENTICATED',
        );
      }
      if (vehicle.isDefault) {
        await client
            .from('vehicles')
            .update({'is_default': false})
            .eq('user_id', userId);
      }
      final row = await client
          .from('vehicles')
          .update({
            'registration_number': vehicle.plateNumber.toUpperCase(),
            'vehicle_type': vehicle.type.name,
            'make': vehicle.make,
            'model': vehicle.modelName,
            'color': vehicle.color,
            'nickname': vehicle.nickname ?? '',
            'is_default': vehicle.isDefault,
          })
          .eq('id', vehicle.id)
          .select()
          .single();
      return _model(row);
    });
  }

  Future<void> delete(String vehicleId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      await client.rpc('archive_vehicle', params: {'p_vehicle': vehicleId});
    });
  }

  VehicleModel _model(Map<String, dynamic> row) {
    return VehicleModel.fromApi({
      'id': row['id'],
      'userId': row['user_id'],
      'registrationNumber': row['registration_number'],
      'type': row['vehicle_type'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
      'make': row['make'],
      'model': row['model'],
      'color': row['color'],
      'isDefault': row['is_default'],
      'nickname': row['nickname'],
    });
  }
}
