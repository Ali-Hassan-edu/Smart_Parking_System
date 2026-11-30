import 'package:smartpark/core/utils/money.dart';

class PricingRule {
  const PricingRule({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.hourlyRate,
    required this.peakMultiplierBasisPoints,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String name;
  final Money hourlyRate;
  final int peakMultiplierBasisPoints;
  final DateTime createdAt;
  final DateTime updatedAt;
}
