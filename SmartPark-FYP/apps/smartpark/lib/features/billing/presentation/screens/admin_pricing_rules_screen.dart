import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminPricingRulesScreen extends StatelessWidget {
  const AdminPricingRulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Pricing rules',
      subtitle: 'A new rule takes a later effective time. Active checkout quotes stay frozen, and a rule used by an open reservation cannot have its rates rewritten.',
      columns: const ['vehicle_class', 'first_hour_minor', 'next_hour_minor', 'peak_multiplier_bps', 'enabled'],
      createLabel: 'Add pricing rule',
      onCreate: () => context.go(RoutePaths.adminCreatePricingRule),
      load: () => staffRows('pricing_rules', orderBy: 'effective_from'),
    );
  }
}
