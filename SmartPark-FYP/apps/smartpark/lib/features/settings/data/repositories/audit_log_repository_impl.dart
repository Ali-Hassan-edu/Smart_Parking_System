import 'package:smartpark/features/settings/data/datasources/audit_log_local_datasource.dart';
import 'package:smartpark/features/settings/data/datasources/audit_log_remote_datasource.dart';
import 'package:smartpark/features/settings/domain/entities/audit_log.dart';
import 'package:smartpark/features/settings/domain/repositories/audit_log_repository.dart';

class AuditLogRepositoryImpl implements AuditLogRepository {
  const AuditLogRepositoryImpl({required this.remote, required this.local});

  final AuditLogRemoteDataSource remote;
  final AuditLogLocalDataSource local;

  @override
  Future<List<AuditLog>> listAuditLogs() {
    throw UnimplementedError(
      'AuditLogRepository.listAuditLogs is not implemented in Phase 1.',
    );
  }
}
