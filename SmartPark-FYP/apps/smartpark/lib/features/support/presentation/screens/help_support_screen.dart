import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Help and support')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: const [
          Text('Reservations'),
          Text('Choose an empty, available bay and confirm the server quote. Overlapping reservations are rejected.'),
          SizedBox(height: AppSpacing.md),
          Text('Arrival'),
          Text('Arrive before the 15-minute hold ends. The operator validates the ticket before the entry barrier opens.'),
          SizedBox(height: AppSpacing.md),
          Text('Payment'),
          Text('Checkout freezes the fee for 10 minutes. Payment uses the SmartPark Demo Wallet only.'),
          SizedBox(height: AppSpacing.md),
          Text('Exit'),
          Text('The exit barrier opens after payment. The session completes after the bay is confirmed empty.'),
        ],
      ),
    );
  }
}
