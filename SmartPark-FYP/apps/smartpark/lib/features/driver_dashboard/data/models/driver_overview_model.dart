import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/driver_dashboard/domain/entities/driver_overview.dart';

class DriverOverviewModel {
  const DriverOverviewModel({
    required this.userId,
    this.activeBookingId,
    required this.walletBalance,
  });

  final String userId;
  final String? activeBookingId;
  final Money walletBalance;

  factory DriverOverviewModel.fromJson(Map<String, dynamic> json) {
    return DriverOverviewModel(
      userId: Json.string(json, 'userId'),
      activeBookingId: Json.optionalString(json, 'activeBookingId'),
      walletBalance: Json.money(json, 'walletBalance'),
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'activeBookingId': activeBookingId,
    'walletBalance': walletBalance.toJson(),
  };

  DriverOverview toEntity() {
    return DriverOverview(
      userId: userId,
      activeBookingId: activeBookingId,
      walletBalance: walletBalance,
    );
  }
}
