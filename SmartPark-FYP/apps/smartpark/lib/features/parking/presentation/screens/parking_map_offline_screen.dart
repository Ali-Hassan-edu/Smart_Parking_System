import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/parking/presentation/widgets/facility_status_board.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingMapOfflineScreen extends StatelessWidget {
  const ParkingMapOfflineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Offline map')),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.md),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.offline),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'OFFLINE',
                  style: TextStyle(color: AppColors.offline, fontWeight: FontWeight.w800, letterSpacing: 1.1),
                ),
                SizedBox(height: AppSpacing.xs),
                Text(
                  'This is the last layout the account can read. New reservations, payments, and gate authorization stay disabled until the server accepts them.',
                ),
              ],
            ),
          ),
          const Expanded(child: FacilityStatusBoard()),
        ],
      ),
    );
  }
}
