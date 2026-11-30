import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminSensorRecalibrationScreen extends StatelessWidget {
  const AdminSensorRecalibrationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Device health',
      title: 'Recalibrate sensor',
    );
  }
}
