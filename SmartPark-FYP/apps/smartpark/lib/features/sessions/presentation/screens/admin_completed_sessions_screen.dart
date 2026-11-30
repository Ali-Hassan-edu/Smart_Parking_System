import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminCompletedSessionsScreen extends StatelessWidget {
  const AdminCompletedSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Sessions',
      title: 'Completed sessions',
    );
  }
}
