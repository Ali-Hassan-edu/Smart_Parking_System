import 'package:smartpark/core/utils/money.dart';

class FeeBreakdown {
  const FeeBreakdown({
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
}
