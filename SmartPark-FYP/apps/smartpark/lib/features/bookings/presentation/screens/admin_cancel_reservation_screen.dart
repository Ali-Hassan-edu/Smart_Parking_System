import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminCancelReservationScreen extends StatelessWidget {
  const AdminCancelReservationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Bookings',
      title: 'Cancel reservation',
    );
  }
}
