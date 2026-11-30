import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class BookingDetailsScreen extends StatelessWidget {
  const BookingDetailsScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Bookings',
      title: 'Booking details',
      subtitle: bookingId,
    );
  }
}
