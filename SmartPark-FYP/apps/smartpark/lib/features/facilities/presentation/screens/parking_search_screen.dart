import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingSearchScreen extends StatelessWidget {
  const ParkingSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Facilities',
      title: 'Search parking',
    );
  }
}
