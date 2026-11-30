import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingSlotSelectionScreen extends StatelessWidget {
  const ParkingSlotSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(feature: 'Parking', title: 'Select a slot');
  }
}
