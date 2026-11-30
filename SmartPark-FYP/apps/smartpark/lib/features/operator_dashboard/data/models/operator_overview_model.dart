import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/operator_dashboard/domain/entities/operator_overview.dart';

class OperatorOverviewModel {
  const OperatorOverviewModel({
    required this.facilityId,
    required this.pendingArrivals,
    required this.activeSessions,
  });

  final String facilityId;
  final int pendingArrivals;
  final int activeSessions;

  factory OperatorOverviewModel.fromJson(Map<String, dynamic> json) {
    return OperatorOverviewModel(
      facilityId: Json.string(json, 'facilityId'),
      pendingArrivals: Json.integer(json, 'pendingArrivals'),
      activeSessions: Json.integer(json, 'activeSessions'),
    );
  }

  Map<String, dynamic> toJson() => {
    'facilityId': facilityId,
    'pendingArrivals': pendingArrivals,
    'activeSessions': activeSessions,
  };

  OperatorOverview toEntity() {
    return OperatorOverview(
      facilityId: facilityId,
      pendingArrivals: pendingArrivals,
      activeSessions: activeSessions,
    );
  }
}
