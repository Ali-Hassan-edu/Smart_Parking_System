import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingMapOfflineScreen extends StatelessWidget {
  const ParkingMapOfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(feature: 'Parking', title: 'Map offline');
  }
}
