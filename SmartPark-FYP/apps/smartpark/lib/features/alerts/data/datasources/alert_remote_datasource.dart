import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/alerts/data/models/alert_model.dart';

class AlertRemoteDataSource {
  const AlertRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<AlertModel>> fetchAll() {
    throw UnimplementedError(
      'AlertRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
