import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminPricingPreviewScreen extends StatelessWidget {
  const AdminPricingPreviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Billing',
      title: 'Pricing preview',
    );
  }
}
