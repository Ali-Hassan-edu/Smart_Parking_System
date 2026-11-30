import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminLayoutSettingsScreen extends StatelessWidget {
  const AdminLayoutSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Layout editor',
      title: 'Layout settings',
    );
  }
}
