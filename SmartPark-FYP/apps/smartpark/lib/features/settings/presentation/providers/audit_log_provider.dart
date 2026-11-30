import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/settings/data/datasources/audit_log_local_datasource.dart';
import 'package:smartpark/features/settings/data/datasources/audit_log_remote_datasource.dart';
import 'package:smartpark/features/settings/data/repositories/audit_log_repository_impl.dart';
import 'package:smartpark/features/settings/domain/repositories/audit_log_repository.dart';
import 'package:smartpark/features/settings/presentation/states/audit_log_state.dart';
import 'package:smartpark/features/settings/domain/usecases/list_audit_logs.dart';

final listAuditLogsProvider = Provider<ListAuditLogs>((ref) {
  return ListAuditLogs(ref.watch(auditLogRepositoryProvider));
});

final auditLogRepositoryProvider = Provider<AuditLogRepository>((ref) {
  return AuditLogRepositoryImpl(
    remote: AuditLogRemoteDataSource(ref.watch(apiClientProvider)),
    local: const AuditLogLocalDataSource(),
  );
});

class AuditLogController extends Notifier<AuditLogState> {
  @override
  AuditLogState build() => const AuditLogState.initial();

  void markUnavailable() {
    state = const AuditLogState(
      errorMessage: 'settings is not implemented in Phase 1.',
    );
  }
}

final auditLogControllerProvider =
    NotifierProvider<AuditLogController, AuditLogState>(AuditLogController.new);
