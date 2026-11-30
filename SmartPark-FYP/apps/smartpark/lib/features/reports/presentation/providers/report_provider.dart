import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/reports/data/datasources/report_local_datasource.dart';
import 'package:smartpark/features/reports/data/datasources/report_remote_datasource.dart';
import 'package:smartpark/features/reports/data/repositories/report_repository_impl.dart';
import 'package:smartpark/features/reports/domain/repositories/report_repository.dart';
import 'package:smartpark/features/reports/presentation/states/report_state.dart';
import 'package:smartpark/features/reports/domain/usecases/list_reports.dart';

final listReportsProvider = Provider<ListReports>((ref) {
  return ListReports(ref.watch(reportRepositoryProvider));
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepositoryImpl(
    remote: ReportRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ReportLocalDataSource(),
  );
});

class ReportController extends Notifier<ReportState> {
  @override
  ReportState build() => const ReportState.initial();

  void markUnavailable() {
    state = const ReportState(
      errorMessage: 'reports is not implemented in Phase 1.',
    );
  }
}

final reportControllerProvider =
    NotifierProvider<ReportController, ReportState>(ReportController.new);
