import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class OperatorSensorAlertsScreen extends StatelessWidget {
  const OperatorSensorAlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Device health',
      title: 'Sensor alerts',
    );
  }
}
