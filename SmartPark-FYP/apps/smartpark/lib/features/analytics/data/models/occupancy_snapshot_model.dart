import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/analytics/domain/entities/occupancy_snapshot.dart';

class OccupancySnapshotModel {
  const OccupancySnapshotModel({
    required this.id,
    required this.facilityId,
    required this.capturedAt,
    required this.occupiedSlots,
    required this.totalSlots,
  });

  final String id;
  final String facilityId;
  final DateTime capturedAt;
  final int occupiedSlots;
  final int totalSlots;

  factory OccupancySnapshotModel.fromJson(Map<String, dynamic> json) {
    return OccupancySnapshotModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      capturedAt: Json.utc(json, 'capturedAt'),
      occupiedSlots: Json.integer(json, 'occupiedSlots'),
      totalSlots: Json.integer(json, 'totalSlots'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'capturedAt': capturedAt.toUtc().toIso8601String(),
    'occupiedSlots': occupiedSlots,
    'totalSlots': totalSlots,
  };

  OccupancySnapshot toEntity() {
    return OccupancySnapshot(
      id: id,
      facilityId: facilityId,
      capturedAt: capturedAt,
      occupiedSlots: occupiedSlots,
      totalSlots: totalSlots,
    );
  }
}
