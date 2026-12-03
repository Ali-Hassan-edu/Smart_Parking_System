import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/simulation/presentation/widgets/live_fleet_map.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorLiveParkingScreen extends StatelessWidget {
  const OperatorLiveParkingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Live yard')),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [LiveFleetMap(staffView: true)],
      ),
    );
  }
}
