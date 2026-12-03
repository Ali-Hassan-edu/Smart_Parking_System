import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/prediction/presentation/screens/parking_prediction_screen.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminPredictionDashboardScreen extends StatelessWidget {
  const AdminPredictionDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: Text('Forecast')),
      body: ForecastBody(),
    );
  }
}
