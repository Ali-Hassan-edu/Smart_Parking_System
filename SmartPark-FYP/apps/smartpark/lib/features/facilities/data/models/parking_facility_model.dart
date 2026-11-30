import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';

class ParkingFacilityModel {
  const ParkingFacilityModel({
    required this.id,
    required this.name,
    required this.address,
    required this.totalSlots,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String address;
  final int totalSlots;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory ParkingFacilityModel.fromApi(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse('${json['createdAt']}')?.toUtc() ??
        DateTime.now().toUtc();
    return ParkingFacilityModel(
      id: '${json['id']}',
      name: '${json['name'] ?? ''}',
      address: '${json['address'] ?? ''}',
      totalSlots: json['totalSlots'] is int ? json['totalSlots'] as int : 0,
      isActive: json['isActive'] is bool ? json['isActive'] as bool : true,
      createdAt: created,
      updatedAt: DateTime.tryParse('${json['updatedAt']}')?.toUtc() ?? created,
    );
  }

  factory ParkingFacilityModel.fromJson(Map<String, dynamic> json) {
    return ParkingFacilityModel(
      id: Json.string(json, 'id'),
      name: Json.string(json, 'name'),
      address: Json.string(json, 'address'),
      totalSlots: Json.integer(json, 'totalSlots'),
      isActive: Json.boolean(json, 'isActive'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'address': address,
    'totalSlots': totalSlots,
    'isActive': isActive,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  ParkingFacility toEntity() {
    return ParkingFacility(
      id: id,
      name: name,
      address: address,
      totalSlots: totalSlots,
      isActive: isActive,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
