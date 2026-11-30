import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class OperatorExitValidationScreen extends StatelessWidget {
  const OperatorExitValidationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Gate control',
      title: 'Exit validation',
    );
  }
}
