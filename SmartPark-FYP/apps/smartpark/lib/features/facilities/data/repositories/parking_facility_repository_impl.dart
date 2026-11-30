import 'package:smartpark/features/facilities/data/datasources/parking_facility_local_datasource.dart';
import 'package:smartpark/features/facilities/data/datasources/parking_facility_remote_datasource.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/domain/repositories/parking_facility_repository.dart';

class ParkingFacilityRepositoryImpl implements ParkingFacilityRepository {
  const ParkingFacilityRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final ParkingFacilityRemoteDataSource remote;
  final ParkingFacilityLocalDataSource local;

  @override
  Future<List<ParkingFacility>> listFacilities() async {
    final facilities = await remote.fetchAll();
    return facilities.map((item) => item.toEntity()).toList();
  }

  @override
  Future<ParkingFacility> getFacility(String facilityId) async {
    return (await remote.fetchOne(facilityId)).toEntity();
  }
}
