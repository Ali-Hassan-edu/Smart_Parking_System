import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';

/// Reservation, occupancy, and sensor health are stored separately.
class ParkingSlot {
  const ParkingSlot({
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
}
