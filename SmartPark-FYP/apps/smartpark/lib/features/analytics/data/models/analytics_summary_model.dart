import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/analytics/domain/entities/analytics_summary.dart';

class AnalyticsSummaryModel {
  const AnalyticsSummaryModel({
    required this.facilityId,
    required this.from,
    required this.to,
    required this.averageOccupancyBasisPoints,
    required this.revenue,
  });

  final String facilityId;
  final DateTime from;
  final DateTime to;
  final int averageOccupancyBasisPoints;
  final Money revenue;

  factory AnalyticsSummaryModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsSummaryModel(
      facilityId: Json.string(json, 'facilityId'),
      from: Json.utc(json, 'from'),
      to: Json.utc(json, 'to'),
      averageOccupancyBasisPoints: Json.integer(
        json,
        'averageOccupancyBasisPoints',
      ),
      revenue: Json.money(json, 'revenue'),
    );
  }

  Map<String, dynamic> toJson() => {
    'facilityId': facilityId,
    'from': from.toUtc().toIso8601String(),
    'to': to.toUtc().toIso8601String(),
    'averageOccupancyBasisPoints': averageOccupancyBasisPoints,
    'revenue': revenue.toJson(),
  };

  AnalyticsSummary toEntity() {
    return AnalyticsSummary(
      facilityId: facilityId,
      from: from,
      to: to,
      averageOccupancyBasisPoints: averageOccupancyBasisPoints,
      revenue: revenue,
    );
  }
}
