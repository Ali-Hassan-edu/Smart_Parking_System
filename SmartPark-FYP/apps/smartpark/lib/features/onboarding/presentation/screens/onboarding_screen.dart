import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(feature: 'Onboarding', title: 'Welcome');
  }
}
