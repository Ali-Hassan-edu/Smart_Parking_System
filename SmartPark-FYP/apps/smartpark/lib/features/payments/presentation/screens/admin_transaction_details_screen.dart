import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminTransactionDetailsScreen extends StatelessWidget {
  const AdminTransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Payments',
      title: 'Transaction details',
    );
  }
}
