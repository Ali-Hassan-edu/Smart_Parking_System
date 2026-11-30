import 'package:smartpark/features/floors/data/datasources/parking_floor_local_datasource.dart';
import 'package:smartpark/features/floors/data/datasources/parking_floor_remote_datasource.dart';
import 'package:smartpark/features/floors/domain/entities/parking_floor.dart';
import 'package:smartpark/features/floors/domain/repositories/parking_floor_repository.dart';

class ParkingFloorRepositoryImpl implements ParkingFloorRepository {
  const ParkingFloorRepositoryImpl({required this.remote, required this.local});

  final ParkingFloorRemoteDataSource remote;
  final ParkingFloorLocalDataSource local;

  @override
  Future<List<ParkingFloor>> listFloors(String facilityId) {
    throw UnimplementedError(
      'ParkingFloorRepository.listFloors is not implemented in Phase 1.',
    );
  }
}
