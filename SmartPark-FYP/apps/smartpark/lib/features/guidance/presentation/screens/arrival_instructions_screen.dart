import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ArrivalInstructionsScreen extends StatelessWidget {
  const ArrivalInstructionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Guidance',
      title: 'Arrival instructions',
    );
  }
}
