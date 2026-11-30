import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class CancelBookingSheet extends StatelessWidget {
  const CancelBookingSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Bookings',
      title: 'Cancel booking',
    );
  }
}
