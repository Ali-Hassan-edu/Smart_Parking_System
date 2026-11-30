import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class ParkingStatusBadge extends StatelessWidget {
  const ParkingStatusBadge({
    required this.reservation,
    required this.occupancy,
    this.offline = false,
    super.key,
  });

  final SlotStatus reservation;
  final OccupancyStatus occupancy;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    if (offline) {
      return const StatusBadge(label: 'Offline', color: AppColors.offline);
    }
    if (occupancy == OccupancyStatus.occupied) {
      return const StatusBadge(label: 'Occupied', color: AppColors.occupied);
    }
    if (reservation == SlotStatus.reserved) {
      return const StatusBadge(label: 'Reserved', color: AppColors.reserved);
    }
    return const StatusBadge(label: 'Available', color: AppColors.available);
  }
}
