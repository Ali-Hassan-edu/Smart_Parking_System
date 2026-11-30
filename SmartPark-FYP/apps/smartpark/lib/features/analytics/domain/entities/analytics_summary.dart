import 'package:smartpark/core/utils/money.dart';

class AnalyticsSummary {
  const AnalyticsSummary({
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
}
