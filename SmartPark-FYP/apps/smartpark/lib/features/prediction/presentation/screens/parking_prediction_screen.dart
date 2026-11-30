import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingPredictionScreen extends StatelessWidget {
  const ParkingPredictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Prediction',
      title: 'Parking prediction',
    );
  }
}
