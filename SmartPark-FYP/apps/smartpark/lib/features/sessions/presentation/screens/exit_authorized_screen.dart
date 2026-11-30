import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ExitAuthorizedScreen extends StatelessWidget {
  const ExitAuthorizedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Sessions',
      title: 'Exit authorized',
    );
  }
}
