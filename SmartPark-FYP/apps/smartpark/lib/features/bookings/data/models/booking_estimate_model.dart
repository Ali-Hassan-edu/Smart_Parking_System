import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_estimate.dart';

class BookingEstimateModel {
  const BookingEstimateModel({
    required this.amount,
    required this.durationMinutes,
    required this.arrivesBy,
  });

  final Money amount;
  final int durationMinutes;
  final DateTime arrivesBy;

  factory BookingEstimateModel.fromJson(Map<String, dynamic> json) {
    return BookingEstimateModel(
      amount: Json.money(json, 'amount'),
      durationMinutes: Json.integer(json, 'durationMinutes'),
      arrivesBy: Json.utc(json, 'arrivesBy'),
    );
  }

  Map<String, dynamic> toJson() => {
    'amount': amount.toJson(),
    'durationMinutes': durationMinutes,
    'arrivesBy': arrivesBy.toUtc().toIso8601String(),
  };

  BookingEstimate toEntity() {
    return BookingEstimate(
      amount: amount,
      durationMinutes: durationMinutes,
      arrivesBy: arrivesBy,
    );
  }
}
