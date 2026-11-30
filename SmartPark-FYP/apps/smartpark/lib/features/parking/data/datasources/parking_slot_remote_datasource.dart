import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/parking/data/models/parking_slot_model.dart';

class ParkingSlotRemoteDataSource {
  const ParkingSlotRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ParkingSlotModel>> fetchAll() {
    return fetchForFacility('');
  }

  Future<List<ParkingSlotModel>> fetchForFacility(String facilityId) async {
    final path = facilityId.isEmpty
        ? '/api/slots'
        : '/api/facilities/$facilityId/slots';
    final data = await client.requestData('GET', path);
    return (data as List)
        .map(
          (item) =>
              ParkingSlotModel.fromApi(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<ParkingSlotModel> fetchOne(String slotId) async {
    final data = await client.requestData('GET', '/api/slots/$slotId');
    return ParkingSlotModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<ParkingSlotModel> updateOperational(
    String slotId,
    String operationalAvailability,
  ) async {
    final data = await client.requestData(
      'PATCH',
      '/api/admin/slots/$slotId',
      body: {'operationalAvailability': operationalAvailability},
    );
    return ParkingSlotModel.fromApi(Map<String, dynamic>.from(data as Map));
  }
}
