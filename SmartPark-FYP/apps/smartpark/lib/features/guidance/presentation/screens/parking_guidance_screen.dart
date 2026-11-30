import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingGuidanceScreen extends StatelessWidget {
  const ParkingGuidanceScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Guidance',
      title: 'Parking guidance',
      subtitle: bookingId,
    );
  }
}
