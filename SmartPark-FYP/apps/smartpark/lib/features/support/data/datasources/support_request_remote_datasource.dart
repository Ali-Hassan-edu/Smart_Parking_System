import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/support/data/models/support_request_model.dart';

class SupportRequestRemoteDataSource {
  const SupportRequestRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<SupportRequestModel>> fetchAll() {
    throw UnimplementedError(
      'SupportRequestRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
