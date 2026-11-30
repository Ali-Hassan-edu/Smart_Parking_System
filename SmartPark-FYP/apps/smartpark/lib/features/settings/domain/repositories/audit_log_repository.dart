import 'package:smartpark/features/settings/domain/entities/audit_log.dart';

abstract interface class AuditLogRepository {
  Future<List<AuditLog>> listAuditLogs();
}
