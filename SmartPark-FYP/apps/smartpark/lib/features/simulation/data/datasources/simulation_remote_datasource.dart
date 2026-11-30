import 'package:smartpark/core/network/api_client.dart';

class SimulationRemoteDataSource {
  const SimulationRemoteDataSource(this.client);

  final ApiClient client;

  Future<void> publish(Map<String, dynamic> event) {
    throw UnimplementedError(
      'SimulationRemoteDataSource.publish is not implemented in Phase 1.',
    );
  }
}
