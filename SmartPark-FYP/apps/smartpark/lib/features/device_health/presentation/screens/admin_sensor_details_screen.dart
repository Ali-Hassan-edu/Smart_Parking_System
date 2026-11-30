import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminSensorDetailsScreen extends StatelessWidget {
  const AdminSensorDetailsScreen({this.sensorId, super.key});

  final String? sensorId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Device health',
      title: 'Sensor details',
      subtitle: sensorId,
    );
  }
}
