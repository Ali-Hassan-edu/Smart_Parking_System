import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SimulationOfflineScreen extends StatelessWidget {
  const SimulationOfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Simulation',
      title: 'Simulator offline',
    );
  }
}
