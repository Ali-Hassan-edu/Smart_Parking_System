import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({required this.status, super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.confirmed || BookingStatus.checkedIn => AppColors.available,
      BookingStatus.cancelled ||
      BookingStatus.expired ||
      BookingStatus.noShow => AppColors.occupied,
      BookingStatus.completed => AppColors.secondaryText,
      BookingStatus.pending => AppColors.reserved,
    };
    return StatusBadge(label: status.name, color: color);
  }
}
