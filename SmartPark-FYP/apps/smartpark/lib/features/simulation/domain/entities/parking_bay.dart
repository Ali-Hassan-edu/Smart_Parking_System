import 'package:smartpark/core/enums/slot_type.dart';

class ParkingBay {
  const ParkingBay({
    required this.id,
    required this.code,
    required this.type,
    required this.x,
    required this.y,
  });

  final String id;
  final String code;
  final SlotType type;
  final double x;
  final double y;
}
