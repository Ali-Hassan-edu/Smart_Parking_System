import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/settings/data/models/audit_log_model.dart';

class AuditLogRemoteDataSource {
  const AuditLogRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<AuditLogModel>> fetchAll() {
    throw UnimplementedError(
      'AuditLogRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
