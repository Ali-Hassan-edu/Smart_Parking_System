import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/domain/repositories/parking_facility_repository.dart';

class ListFacilities {
  const ListFacilities(this.repository);

  final ParkingFacilityRepository repository;

  Future<List<ParkingFacility>> call() {
    return repository.listFacilities();
  }
}
