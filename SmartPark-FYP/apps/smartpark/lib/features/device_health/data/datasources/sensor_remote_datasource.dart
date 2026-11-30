import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/device_health/data/models/sensor_model.dart';

class SensorRemoteDataSource {
  const SensorRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<SensorModel>> fetchAll() {
    throw UnimplementedError(
      'SensorRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
