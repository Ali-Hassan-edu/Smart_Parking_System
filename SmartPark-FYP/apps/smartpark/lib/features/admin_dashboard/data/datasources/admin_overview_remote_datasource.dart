import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/admin_dashboard/data/models/admin_overview_model.dart';

class AdminOverviewRemoteDataSource {
  const AdminOverviewRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<AdminOverviewModel>> fetchAll() {
    throw UnimplementedError(
      'AdminOverviewRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
