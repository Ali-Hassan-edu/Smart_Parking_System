import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/domain/repositories/parking_facility_repository.dart';

class GetFacility {
  const GetFacility(this.repository);

  final ParkingFacilityRepository repository;

  Future<ParkingFacility> call(String facilityId) {
    return repository.getFacility(facilityId);
  }
}
