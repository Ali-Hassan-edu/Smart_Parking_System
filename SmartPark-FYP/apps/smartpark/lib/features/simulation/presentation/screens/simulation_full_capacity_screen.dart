import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SimulationFullCapacityScreen extends StatelessWidget {
  const SimulationFullCapacityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Simulation',
      title: 'Full capacity',
    );
  }
}
