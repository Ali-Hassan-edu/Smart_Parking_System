import 'package:smartpark/features/gate_control/data/datasources/gate_local_datasource.dart';
import 'package:smartpark/features/gate_control/data/datasources/gate_remote_datasource.dart';
import 'package:smartpark/features/gate_control/domain/entities/gate.dart';
import 'package:smartpark/features/gate_control/domain/entities/gate_event.dart';
import 'package:smartpark/features/gate_control/domain/repositories/gate_repository.dart';

class GateRepositoryImpl implements GateRepository {
  const GateRepositoryImpl({required this.remote, required this.local});

  final GateRemoteDataSource remote;
  final GateLocalDataSource local;

  @override
  Future<List<Gate>> listGates(String facilityId) {
    throw UnimplementedError(
      'GateRepository.listGates is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<GateEvent>> listGateEvents(String gateId) {
    throw UnimplementedError(
      'GateRepository.listGateEvents is not implemented in Phase 1.',
    );
  }
}
