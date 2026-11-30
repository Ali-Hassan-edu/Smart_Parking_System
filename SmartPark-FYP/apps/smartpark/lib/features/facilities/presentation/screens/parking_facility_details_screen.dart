import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingFacilityDetailsScreen extends StatelessWidget {
  const ParkingFacilityDetailsScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Facilities',
      title: 'Facility details',
      subtitle: facilityId,
    );
  }
}
