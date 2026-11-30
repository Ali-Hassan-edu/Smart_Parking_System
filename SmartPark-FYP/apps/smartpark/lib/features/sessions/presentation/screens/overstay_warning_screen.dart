import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class OverstayWarningScreen extends StatelessWidget {
  const OverstayWarningScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Sessions',
      title: 'Overstay warning',
    );
  }
}
