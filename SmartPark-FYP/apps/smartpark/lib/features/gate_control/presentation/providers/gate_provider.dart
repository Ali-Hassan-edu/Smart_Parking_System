import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/gate_control/data/datasources/gate_local_datasource.dart';
import 'package:smartpark/features/gate_control/data/datasources/gate_remote_datasource.dart';
import 'package:smartpark/features/gate_control/data/repositories/gate_repository_impl.dart';
import 'package:smartpark/features/gate_control/domain/repositories/gate_repository.dart';
import 'package:smartpark/features/gate_control/presentation/states/gate_state.dart';
import 'package:smartpark/features/gate_control/domain/usecases/list_gates.dart';

final listGatesProvider = Provider<ListGates>((ref) {
  return ListGates(ref.watch(gateRepositoryProvider));
});

final gateRepositoryProvider = Provider<GateRepository>((ref) {
  return GateRepositoryImpl(
    remote: GateRemoteDataSource(ref.watch(apiClientProvider)),
    local: const GateLocalDataSource(),
  );
});

class GateController extends Notifier<GateState> {
  @override
  GateState build() => const GateState.initial();

  void markUnavailable() {
    state = const GateState(
      errorMessage: 'gate_control is not implemented in Phase 1.',
    );
  }
}

final gateControllerProvider = NotifierProvider<GateController, GateState>(
  GateController.new,
);
