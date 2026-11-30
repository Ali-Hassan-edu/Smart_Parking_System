import 'package:smartpark/features/settings/domain/entities/audit_log.dart';
import 'package:smartpark/features/settings/domain/repositories/audit_log_repository.dart';

class ListAuditLogs {
  const ListAuditLogs(this.repository);

  final AuditLogRepository repository;

  Future<List<AuditLog>> call() {
    throw UnimplementedError(
      'ListAuditLogs.call is not implemented in Phase 1.',
    );
  }
}
