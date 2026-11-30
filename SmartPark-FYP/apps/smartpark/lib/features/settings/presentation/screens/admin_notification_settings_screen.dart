import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminNotificationSettingsScreen extends StatelessWidget {
  const AdminNotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Settings',
      title: 'Notification settings',
    );
  }
}
