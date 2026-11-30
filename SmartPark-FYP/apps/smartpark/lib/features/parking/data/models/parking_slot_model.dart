import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';

class ParkingSlotModel {
  const ParkingSlotModel({
    required this.id,
    required this.facilityId,
    required this.floorId,
    required this.zoneId,
    required this.code,
    required this.type,
    required this.reservationStatus,
    required this.occupancy,
    required this.sensorHealth,
    required this.createdAt,
    required this.updatedAt,
    this.operationalAvailability = 'available',
    this.x = 0,
    this.y = 0,
    this.width = 0,
    this.height = 0,
  });

  final String id;
  final String facilityId;
  final String floorId;
  final String zoneId;
  final String code;
  final SlotType type;
  final SlotStatus reservationStatus;
  final OccupancyStatus occupancy;
  final SensorHealthStatus sensorHealth;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String operationalAvailability;
  final double x;
  final double y;
  final double width;
  final double height;

  factory ParkingSlotModel.fromJson(Map<String, dynamic> json) {
    return ParkingSlotModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      floorId: Json.string(json, 'floorId'),
      zoneId: Json.string(json, 'zoneId'),
      code: Json.string(json, 'code'),
      type: Json.enumeration(SlotType.values, json, 'type'),
      reservationStatus: Json.enumeration(
        SlotStatus.values,
        json,
        'reservationStatus',
      ),
      occupancy: Json.enumeration(OccupancyStatus.values, json, 'occupancy'),
      sensorHealth: Json.enumeration(
        SensorHealthStatus.values,
        json,
        'sensorHealth',
      ),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  factory ParkingSlotModel.fromApi(Map<String, dynamic> json) {
    final geometry = json['geometry'] is Map
        ? Map<String, dynamic>.from(json['geometry'] as Map)
        : const <String, dynamic>{};
    final created =
        DateTime.tryParse('${json['createdAt']}')?.toUtc() ??
        DateTime.now().toUtc();
    return ParkingSlotModel(
      id: '${json['id']}',
      facilityId: '${json['facilityId']}',
      floorId: '${json['floorId']}',
      zoneId: '${json['zoneId']}',
      code: '${json['code']}',
      type: SlotType.values.byName('${json['slotType'] ?? json['type']}'),
      reservationStatus: _reservation('${json['reservationAvailability']}'),
      occupancy: _occupancy('${json['physicalOccupancy']}'),
      sensorHealth: _health('${json['sensorHealth']}'),
      operationalAvailability:
          '${json['operationalAvailability'] ?? 'available'}',
      x: (geometry['x'] as num?)?.toDouble() ?? 0,
      y: (geometry['y'] as num?)?.toDouble() ?? 0,
      width: (geometry['width'] as num?)?.toDouble() ?? 0,
      height: (geometry['height'] as num?)?.toDouble() ?? 0,
      createdAt: created,
      updatedAt: DateTime.tryParse('${json['updatedAt']}')?.toUtc() ?? created,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'floorId': floorId,
    'zoneId': zoneId,
    'code': code,
    'type': type.name,
    'reservationStatus': reservationStatus.name,
    'occupancy': occupancy.name,
    'sensorHealth': sensorHealth.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  ParkingSlot toEntity() {
    return ParkingSlot(
      id: id,
      facilityId: facilityId,
      floorId: floorId,
      zoneId: zoneId,
      code: code,
      type: type,
      reservationStatus: reservationStatus,
      occupancy: occupancy,
      sensorHealth: sensorHealth,
      createdAt: createdAt,
      updatedAt: updatedAt,
      operationalAvailability: operationalAvailability,
      x: x,
      y: y,
      width: width,
      height: height,
    );
  }
}

SlotStatus _reservation(String value) {
  for (final status in SlotStatus.values) {
    if (status.name == value) {
      return status;
    }
  }
  return SlotStatus.unavailable;
}

OccupancyStatus _occupancy(String value) {
  for (final status in OccupancyStatus.values) {
    if (status.name == value) {
      return status;
    }
  }
  return OccupancyStatus.unknown;
}

SensorHealthStatus _health(String value) {
  switch (value) {
    case 'healthy':
      return SensorHealthStatus.healthy;
    case 'degraded':
      return SensorHealthStatus.noisy;
    case 'fault':
      return SensorHealthStatus.stuck;
    case 'offline':
    case 'unknown':
      return SensorHealthStatus.offline;
    default:
      return SensorHealthStatus.offline;
  }
}
