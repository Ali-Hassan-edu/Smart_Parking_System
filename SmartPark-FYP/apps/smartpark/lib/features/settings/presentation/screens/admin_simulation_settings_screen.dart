import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminSimulationSettingsScreen extends StatelessWidget {
  const AdminSimulationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Settings',
      title: 'Simulation settings',
    );
  }
}
