import 'package:smartpark/features/settings/data/models/audit_log_model.dart';

class AuditLogLocalDataSource {
  const AuditLogLocalDataSource();

  Future<void> cache(List<AuditLogModel> items) {
    throw UnimplementedError(
      'AuditLogLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}
