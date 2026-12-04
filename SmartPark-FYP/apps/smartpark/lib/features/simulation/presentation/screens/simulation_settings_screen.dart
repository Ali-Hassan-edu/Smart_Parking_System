import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class SimulationSettingsScreen extends StatelessWidget {
  const SimulationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Yard controls')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text(
            'Pause, resume, speed, Generate 5, Generate 10, Authorization test, and Exit selected are on the live yard. They are not saved as facility settings.',
            style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.onSurface),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text(
            'Generate and Reset demo only change bookings whose reference starts with FIX-. Customer bookings stay.',
            style: TextStyle(fontSize: 16, height: 1.4, color: AppColors.onSurface),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Open the yard',
            icon: Icons.map_outlined,
            onPressed: () => context.go(RoutePaths.adminLiveParking),
          ),
        ],
      ),
    );
  }
}