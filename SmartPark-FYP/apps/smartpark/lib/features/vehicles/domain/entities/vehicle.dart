import 'package:smartpark/core/enums/vehicle_type.dart';

class Vehicle {
  const Vehicle({
    required this.id,
    required this.userId,
    required this.plateNumber,
    required this.type,
    this.nickname,
    required this.createdAt,
    required this.updatedAt,
    this.make = '',
    this.modelName = '',
    this.color = '',
    this.isDefault = false,
  });

  final String id;
  final String userId;
  final String plateNumber;
  final VehicleType type;
  final String? nickname;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String make;
  final String modelName;
  final String color;
  final bool isDefault;
}
