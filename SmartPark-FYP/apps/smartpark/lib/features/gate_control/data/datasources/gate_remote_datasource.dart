import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/gate_control/data/models/gate_model.dart';

class GateRemoteDataSource {
  const GateRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<GateModel>> fetchAll() {
    throw UnimplementedError(
      'GateRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
