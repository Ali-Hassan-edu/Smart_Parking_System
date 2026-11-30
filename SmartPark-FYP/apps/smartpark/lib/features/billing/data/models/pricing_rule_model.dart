import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/billing/domain/entities/pricing_rule.dart';

class PricingRuleModel {
  const PricingRuleModel({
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

  factory PricingRuleModel.fromJson(Map<String, dynamic> json) {
    return PricingRuleModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      name: Json.string(json, 'name'),
      hourlyRate: Json.money(json, 'hourlyRate'),
      peakMultiplierBasisPoints: Json.integer(
        json,
        'peakMultiplierBasisPoints',
      ),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'name': name,
    'hourlyRate': hourlyRate.toJson(),
    'peakMultiplierBasisPoints': peakMultiplierBasisPoints,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  PricingRule toEntity() {
    return PricingRule(
      id: id,
      facilityId: facilityId,
      name: name,
      hourlyRate: hourlyRate,
      peakMultiplierBasisPoints: peakMultiplierBasisPoints,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
