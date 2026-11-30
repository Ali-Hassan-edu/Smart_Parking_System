import 'package:smartpark/core/utils/money.dart';

class DriverOverview {
  const DriverOverview({
    required this.userId,
    this.activeBookingId,
    required this.walletBalance,
  });

  final String userId;
  final String? activeBookingId;
  final Money walletBalance;
}
