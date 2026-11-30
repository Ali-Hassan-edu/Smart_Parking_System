import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class PaymentMethodScreen extends StatelessWidget {
  const PaymentMethodScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Payments',
      title: 'Payment method',
      subtitle: sessionId,
    );
  }
}
