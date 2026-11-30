import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingSlotUnavailableScreen extends StatelessWidget {
  const ParkingSlotUnavailableScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Parking',
      title: 'Slot unavailable',
    );
  }
}
