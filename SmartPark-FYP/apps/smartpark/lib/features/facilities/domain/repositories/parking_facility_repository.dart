import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';

abstract interface class ParkingFacilityRepository {
  Future<List<ParkingFacility>> listFacilities();
  Future<ParkingFacility> getFacility(String facilityId);
}
