import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class InsufficientBalanceScreen extends StatelessWidget {
  const InsufficientBalanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Payments',
      title: 'Insufficient balance',
    );
  }
}
