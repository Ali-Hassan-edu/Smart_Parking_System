import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class CheckoutScreen extends StatelessWidget {
  const CheckoutScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Billing',
      title: 'Checkout',
      subtitle: sessionId,
    );
  }
}
