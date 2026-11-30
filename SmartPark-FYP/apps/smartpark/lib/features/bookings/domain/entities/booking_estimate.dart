import 'package:smartpark/core/utils/money.dart';

class BookingEstimate {
  const BookingEstimate({
    required this.amount,
    required this.durationMinutes,
    required this.arrivesBy,
  });

  final Money amount;
  final int durationMinutes;
  final DateTime arrivesBy;
}
