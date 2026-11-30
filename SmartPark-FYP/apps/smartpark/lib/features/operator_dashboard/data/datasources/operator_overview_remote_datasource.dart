import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/operator_dashboard/data/models/operator_overview_model.dart';

class OperatorOverviewRemoteDataSource {
  const OperatorOverviewRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<OperatorOverviewModel>> fetchAll() {
    throw UnimplementedError(
      'OperatorOverviewRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
