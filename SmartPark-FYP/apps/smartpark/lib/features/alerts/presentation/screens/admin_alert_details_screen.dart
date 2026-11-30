import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminAlertDetailsScreen extends StatelessWidget {
  const AdminAlertDetailsScreen({this.alertId, super.key});

  final String? alertId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Alerts',
      title: 'Alert details',
      subtitle: alertId,
    );
  }
}
