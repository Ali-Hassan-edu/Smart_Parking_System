import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/billing/domain/entities/fee_breakdown.dart';

class FeeBreakdownModel {
  const FeeBreakdownModel({
    required this.sessionId,
    required this.hourlyRate,
    required this.peakMultiplierBasisPoints,
    required this.durationMinutes,
    required this.total,
  });

  final String sessionId;
  final Money hourlyRate;
  final int peakMultiplierBasisPoints;
  final int durationMinutes;
  final Money total;

  factory FeeBreakdownModel.fromJson(Map<String, dynamic> json) {
    return FeeBreakdownModel(
      sessionId: Json.string(json, 'sessionId'),
      hourlyRate: Json.money(json, 'hourlyRate'),
      peakMultiplierBasisPoints: Json.integer(
        json,
        'peakMultiplierBasisPoints',
      ),
      durationMinutes: Json.integer(json, 'durationMinutes'),
      total: Json.money(json, 'total'),
    );
  }

  Map<String, dynamic> toJson() => {
    'sessionId': sessionId,
    'hourlyRate': hourlyRate.toJson(),
    'peakMultiplierBasisPoints': peakMultiplierBasisPoints,
    'durationMinutes': durationMinutes,
    'total': total.toJson(),
  };

  FeeBreakdown toEntity() {
    return FeeBreakdown(
      sessionId: sessionId,
      hourlyRate: hourlyRate,
      peakMultiplierBasisPoints: peakMultiplierBasisPoints,
      durationMinutes: durationMinutes,
      total: total,
    );
  }
}
