import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminBookingCalendarScreen extends StatelessWidget {
  const AdminBookingCalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Bookings',
      title: 'Booking calendar',
    );
  }
}
