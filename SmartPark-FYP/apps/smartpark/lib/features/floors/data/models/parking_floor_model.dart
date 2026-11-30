import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/floors/domain/entities/parking_floor.dart';

class ParkingFloorModel {
  const ParkingFloorModel({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.level,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String name;
  final int level;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ParkingFloorModel.fromJson(Map<String, dynamic> json) {
    return ParkingFloorModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      name: Json.string(json, 'name'),
      level: Json.integer(json, 'level'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'name': name,
    'level': level,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  ParkingFloor toEntity() {
    return ParkingFloor(
      id: id,
      facilityId: facilityId,
      name: name,
      level: level,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
