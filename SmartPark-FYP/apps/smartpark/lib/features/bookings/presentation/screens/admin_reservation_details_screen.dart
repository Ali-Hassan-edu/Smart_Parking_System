import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminReservationDetailsScreen extends StatelessWidget {
  const AdminReservationDetailsScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Bookings',
      title: 'Reservation details',
      subtitle: bookingId,
    );
  }
}
