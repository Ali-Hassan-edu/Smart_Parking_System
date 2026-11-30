import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingDiscoveryScreen extends StatelessWidget {
  const ParkingDiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Facilities',
      title: 'Find parking',
    );
  }
}
