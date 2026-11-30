import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/admin_dashboard/domain/entities/admin_overview.dart';

class AdminOverviewModel {
  const AdminOverviewModel({
    required this.facilityId,
    required this.availableSlots,
    required this.occupiedSlots,
    required this.activeSessions,
  });

  final String facilityId;
  final int availableSlots;
  final int occupiedSlots;
  final int activeSessions;

  factory AdminOverviewModel.fromJson(Map<String, dynamic> json) {
    return AdminOverviewModel(
      facilityId: Json.string(json, 'facilityId'),
      availableSlots: Json.integer(json, 'availableSlots'),
      occupiedSlots: Json.integer(json, 'occupiedSlots'),
      activeSessions: Json.integer(json, 'activeSessions'),
    );
  }

  Map<String, dynamic> toJson() => {
    'facilityId': facilityId,
    'availableSlots': availableSlots,
    'occupiedSlots': occupiedSlots,
    'activeSessions': activeSessions,
  };

  AdminOverview toEntity() {
    return AdminOverview(
      facilityId: facilityId,
      availableSlots: availableSlots,
      occupiedSlots: occupiedSlots,
      activeSessions: activeSessions,
    );
  }
}
