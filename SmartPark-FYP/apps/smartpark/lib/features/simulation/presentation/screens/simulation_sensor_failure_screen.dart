import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SimulationSensorFailureScreen extends StatelessWidget {
  const SimulationSensorFailureScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Simulation',
      title: 'Sensor failure',
    );
  }
}
