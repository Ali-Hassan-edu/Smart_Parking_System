import 'package:smartpark/core/enums/gate_status.dart';

class VirtualGate {
  const VirtualGate({
    required this.id,
    required this.direction,
    required this.status,
  });

  final String id;
  final String direction;
  final GateStatus status;
}
