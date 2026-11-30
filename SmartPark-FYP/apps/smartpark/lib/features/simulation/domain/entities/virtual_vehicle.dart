import 'package:smartpark/core/enums/vehicle_type.dart';

class VirtualVehicle {
  const VirtualVehicle({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
  });

  final String id;
  final VehicleType type;
  final double x;
  final double y;
}
