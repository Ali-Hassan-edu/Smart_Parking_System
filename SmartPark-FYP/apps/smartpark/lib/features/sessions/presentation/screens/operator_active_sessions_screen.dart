import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class OperatorActiveSessionsScreen extends StatelessWidget {
  const OperatorActiveSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Sessions',
      title: 'Active sessions',
    );
  }
}
