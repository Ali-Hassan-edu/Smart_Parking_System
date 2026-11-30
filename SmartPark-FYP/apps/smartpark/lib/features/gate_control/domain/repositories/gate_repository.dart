import 'package:smartpark/features/gate_control/domain/entities/gate.dart';
import 'package:smartpark/features/gate_control/domain/entities/gate_event.dart';

abstract interface class GateRepository {
  Future<List<Gate>> listGates(String facilityId);
  Future<List<GateEvent>> listGateEvents(String gateId);
}
