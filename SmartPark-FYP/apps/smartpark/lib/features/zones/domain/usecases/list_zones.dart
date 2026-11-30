import 'package:smartpark/features/zones/domain/entities/parking_zone.dart';
import 'package:smartpark/features/zones/domain/repositories/parking_zone_repository.dart';

class ListZones {
  const ListZones(this.repository);

  final ParkingZoneRepository repository;

  Future<List<ParkingZone>> call(String floorId) {
    throw UnimplementedError('ListZones.call is not implemented in Phase 1.');
  }
}
