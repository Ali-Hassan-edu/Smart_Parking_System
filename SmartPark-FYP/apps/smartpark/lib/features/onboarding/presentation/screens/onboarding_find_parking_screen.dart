import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class OnboardingFindParkingScreen extends StatelessWidget {
  const OnboardingFindParkingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Onboarding',
      title: 'Find parking',
    );
  }
}
