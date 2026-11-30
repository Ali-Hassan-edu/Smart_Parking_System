import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingSlotDetailsScreen extends StatelessWidget {
  const ParkingSlotDetailsScreen({this.slotId, super.key});

  final String? slotId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Parking',
      title: 'Slot details',
      subtitle: slotId,
    );
  }
}
