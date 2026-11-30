import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/facilities/data/models/parking_facility_model.dart';

class ParkingFacilityRemoteDataSource {
  const ParkingFacilityRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingFacilityModel>> fetchAll() async {
    final data = await client.requestData('GET', '/api/facilities');
    return _list(data);
  }

  Future<ParkingFacilityModel> fetchOne(String facilityId) async {
    final data = await client.requestData('GET', '/api/facilities/$facilityId');
    return ParkingFacilityModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  List<ParkingFacilityModel> _list(Object? data) {
    return (data as List)
        .map(
          (item) => ParkingFacilityModel.fromApi(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }
}
