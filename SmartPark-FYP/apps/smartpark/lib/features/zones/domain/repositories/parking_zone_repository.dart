import 'package:smartpark/features/zones/domain/entities/parking_zone.dart';

abstract interface class ParkingZoneRepository {
  Future<List<ParkingZone>> listZones(String floorId);
}
