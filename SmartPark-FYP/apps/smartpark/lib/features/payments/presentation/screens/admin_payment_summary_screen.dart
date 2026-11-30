import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminPaymentSummaryScreen extends StatelessWidget {
  const AdminPaymentSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Payments',
      title: 'Payment summary',
    );
  }
}
