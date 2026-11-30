import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class SimulationOfflineQueueScreen extends StatelessWidget {
  const SimulationOfflineQueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Simulation',
      title: 'Offline queue',
    );
  }
}
