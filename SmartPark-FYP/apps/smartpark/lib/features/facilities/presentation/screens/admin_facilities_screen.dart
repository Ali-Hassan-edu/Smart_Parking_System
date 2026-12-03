import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminFacilitiesScreen extends StatelessWidget {
  const AdminFacilitiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Facilities',
      subtitle: 'Open a row to edit hours or disable the facility. Disabled facilities cannot take new reservations.',
      columns: const ['name', 'address', 'opens_at', 'closes_at', 'status'],
      createLabel: 'Add facility',
      onCreate: () => context.go(RoutePaths.adminAddFacility),
      onOpen: (row) => context.go(
        RoutePaths.adminFacilityDetails.replaceFirst(':facilityId', '${row['id']}'),
      ),
      load: () => staffRows('facilities', columns: 'id, name, address, opens_at, closes_at, status', orderBy: 'name'),
    );
  }
}
