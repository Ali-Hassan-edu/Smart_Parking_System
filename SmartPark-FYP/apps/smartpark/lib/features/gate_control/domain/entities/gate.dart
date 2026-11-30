import 'package:smartpark/core/enums/gate_status.dart';

class Gate {
  const Gate({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.direction,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String name;
  final String direction;
  final GateStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
}
