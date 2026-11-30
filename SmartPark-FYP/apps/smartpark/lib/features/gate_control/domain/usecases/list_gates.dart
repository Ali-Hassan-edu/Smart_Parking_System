import 'package:smartpark/features/gate_control/domain/entities/gate.dart';
import 'package:smartpark/features/gate_control/domain/repositories/gate_repository.dart';

class ListGates {
  const ListGates(this.repository);

  final GateRepository repository;

  Future<List<Gate>> call(String facilityId) {
    throw UnimplementedError('ListGates.call is not implemented in Phase 1.');
  }
}
