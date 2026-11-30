import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminFacilityDetailsScreen extends StatelessWidget {
  const AdminFacilityDetailsScreen({this.facilityId, super.key});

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
