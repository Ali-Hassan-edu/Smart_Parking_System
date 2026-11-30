import 'package:smartpark/features/floors/domain/entities/parking_floor.dart';
import 'package:smartpark/features/floors/domain/repositories/parking_floor_repository.dart';

class ListFloors {
  const ListFloors(this.repository);

  final ParkingFloorRepository repository;

  Future<List<ParkingFloor>> call(String facilityId) {
    throw UnimplementedError('ListFloors.call is not implemented in Phase 1.');
  }
}
