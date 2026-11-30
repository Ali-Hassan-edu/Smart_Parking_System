import 'package:smartpark/features/simulation/data/datasources/simulation_local_datasource.dart';
import 'package:smartpark/features/simulation/data/datasources/simulation_remote_datasource.dart';
import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/repositories/simulation_repository.dart';

class SimulationRepositoryImpl implements SimulationRepository {
  const SimulationRepositoryImpl({required this.remote, required this.local});

  final SimulationRemoteDataSource remote;
  final SimulationLocalDataSource local;

  @override
  Future<void> publish(SimulationEvent event) {
    throw UnimplementedError(
      'SimulationRepository.publish is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<SimulationEvent>> recent(String facilityId) {
    throw UnimplementedError(
      'Recent simulation events are not implemented in Phase 1.',
    );
  }
}
