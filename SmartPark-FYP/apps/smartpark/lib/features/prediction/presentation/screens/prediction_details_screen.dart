import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class PredictionDetailsScreen extends StatelessWidget {
  const PredictionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Prediction',
      title: 'Prediction details',
    );
  }
}
