import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AppearanceSettingsScreen extends StatelessWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Appearance'),
      ),
      body: const AppearanceChoices(),
    );
  }
}

class AppearanceChoices extends StatelessWidget {
  const AppearanceChoices({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        ListTile(
          title: Text('SmartPark palette'),
          subtitle: Text(
            'Navy, teal, and a light surface. The phone dark setting does not recolor the app.',
          ),
        ),
        ListTile(
          title: Text('Arrival hold'),
          subtitle: Text(
            'Fixed at 15 minutes after the scheduled arrival. This is not a preference.',
          ),
        ),
        ListTile(
          title: Text('Occupancy confirmation'),
          subtitle: Text(
            'Three matching sensor readings are required. This is not a preference.',
          ),
        ),
      ],
    );
  }
}
