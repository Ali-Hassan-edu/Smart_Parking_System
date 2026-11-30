import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SimulationVehicleEntryScreen extends StatelessWidget {
  const SimulationVehicleEntryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Simulation',
      title: 'Vehicle entry',
    );
  }
}
