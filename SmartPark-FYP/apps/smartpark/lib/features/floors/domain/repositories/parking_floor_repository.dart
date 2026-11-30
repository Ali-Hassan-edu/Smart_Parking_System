import 'package:smartpark/features/floors/domain/entities/parking_floor.dart';

abstract interface class ParkingFloorRepository {
  Future<List<ParkingFloor>> listFloors(String facilityId);
}
