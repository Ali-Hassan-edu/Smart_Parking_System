import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/operator_dashboard/data/datasources/operator_overview_local_datasource.dart';
import 'package:smartpark/features/operator_dashboard/data/datasources/operator_overview_remote_datasource.dart';
import 'package:smartpark/features/operator_dashboard/data/repositories/operator_overview_repository_impl.dart';
import 'package:smartpark/features/operator_dashboard/domain/repositories/operator_overview_repository.dart';
import 'package:smartpark/features/operator_dashboard/presentation/states/operator_overview_state.dart';
import 'package:smartpark/features/operator_dashboard/domain/usecases/load_operator_overview.dart';

final loadOperatorOverviewProvider = Provider<LoadOperatorOverview>((ref) {
  return LoadOperatorOverview(ref.watch(operatorOverviewRepositoryProvider));
});

final operatorOverviewRepositoryProvider = Provider<OperatorOverviewRepository>(
  (ref) {
    return OperatorOverviewRepositoryImpl(
      remote: OperatorOverviewRemoteDataSource(ref.watch(apiClientProvider)),
      local: const OperatorOverviewLocalDataSource(),
    );
  },
);

class OperatorOverviewController extends Notifier<OperatorOverviewState> {
  @override
  OperatorOverviewState build() => const OperatorOverviewState.initial();

  void markUnavailable() {
    state = const OperatorOverviewState(
      errorMessage: 'operator_dashboard is not implemented in Phase 1.',
    );
  }
}

final operatorOverviewControllerProvider =
    NotifierProvider<OperatorOverviewController, OperatorOverviewState>(
      OperatorOverviewController.new,
    );
