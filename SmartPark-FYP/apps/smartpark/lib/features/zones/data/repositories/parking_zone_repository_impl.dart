import 'package:smartpark/features/zones/data/datasources/parking_zone_local_datasource.dart';
import 'package:smartpark/features/zones/data/datasources/parking_zone_remote_datasource.dart';
import 'package:smartpark/features/zones/domain/entities/parking_zone.dart';
import 'package:smartpark/features/zones/domain/repositories/parking_zone_repository.dart';

class ParkingZoneRepositoryImpl implements ParkingZoneRepository {
  const ParkingZoneRepositoryImpl({required this.remote, required this.local});

  final ParkingZoneRemoteDataSource remote;
  final ParkingZoneLocalDataSource local;

  @override
  Future<List<ParkingZone>> listZones(String floorId) {
    throw UnimplementedError(
      'ParkingZoneRepository.listZones is not implemented in Phase 1.',
    );
  }
}
