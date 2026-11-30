import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class BookingExpiredScreen extends StatelessWidget {
  const BookingExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Bookings',
      title: 'Booking expired',
    );
  }
}
