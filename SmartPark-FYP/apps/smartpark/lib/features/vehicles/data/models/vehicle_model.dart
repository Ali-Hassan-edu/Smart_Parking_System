import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';

class VehicleModel {
  const VehicleModel({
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

  factory VehicleModel.fromApi(Map<String, dynamic> json) {
    final created =
        DateTime.tryParse('${json['createdAt']}')?.toUtc() ??
        DateTime.now().toUtc();
    return VehicleModel(
      id: '${json['id']}',
      userId: '${json['userId']}',
      plateNumber: '${json['registrationNumber'] ?? json['plateNumber']}',
      type: VehicleType.values.byName('${json['type']}'),
      createdAt: created,
      updatedAt: DateTime.tryParse('${json['updatedAt']}')?.toUtc() ?? created,
      make: '${json['make'] ?? ''}',
      modelName: '${json['model'] ?? ''}',
      color: '${json['color'] ?? ''}',
      isDefault: json['isDefault'] == true,
      nickname: '${json['nickname'] ?? ''}',
    );
  }

  factory VehicleModel.fromJson(Map<String, dynamic> json) {
    return VehicleModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      plateNumber: Json.string(json, 'plateNumber'),
      type: Json.enumeration(VehicleType.values, json, 'type'),
      nickname: Json.optionalString(json, 'nickname'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'plateNumber': plateNumber,
    'type': type.name,
    'nickname': nickname,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Vehicle toEntity() {
    return Vehicle(
      id: id,
      userId: userId,
      plateNumber: plateNumber,
      type: type,
      nickname: nickname,
      createdAt: createdAt,
      updatedAt: updatedAt,
      make: make,
      modelName: modelName,
      color: color,
      isDefault: isDefault,
    );
  }
}
