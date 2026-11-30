import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/driver_dashboard/data/models/driver_overview_model.dart';

class DriverOverviewRemoteDataSource {
  const DriverOverviewRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<DriverOverviewModel>> fetchAll() {
    throw UnimplementedError(
      'DriverOverviewRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
