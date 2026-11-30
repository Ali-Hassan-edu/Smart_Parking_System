import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/zones/domain/entities/parking_zone.dart';

class ParkingZoneModel {
  const ParkingZoneModel({
    required this.id,
    required this.facilityId,
    required this.floorId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String floorId;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ParkingZoneModel.fromJson(Map<String, dynamic> json) {
    return ParkingZoneModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      floorId: Json.string(json, 'floorId'),
      name: Json.string(json, 'name'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'floorId': floorId,
    'name': name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  ParkingZone toEntity() {
    return ParkingZone(
      id: id,
      facilityId: facilityId,
      floorId: floorId,
      name: name,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
