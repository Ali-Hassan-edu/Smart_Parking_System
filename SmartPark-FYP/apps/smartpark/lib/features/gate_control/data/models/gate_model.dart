import 'package:smartpark/core/enums/gate_status.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/gate_control/domain/entities/gate.dart';

class GateModel {
  const GateModel({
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

  factory GateModel.fromJson(Map<String, dynamic> json) {
    return GateModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      name: Json.string(json, 'name'),
      direction: Json.string(json, 'direction'),
      status: Json.enumeration(GateStatus.values, json, 'status'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'name': name,
    'direction': direction,
    'status': status.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Gate toEntity() {
    return Gate(
      id: id,
      facilityId: facilityId,
      name: name,
      direction: direction,
      status: status,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
