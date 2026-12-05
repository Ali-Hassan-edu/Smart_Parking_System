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
      adminSection: 'Billing',
      adminIcon: Icons.price_change_outlined,
      subtitle:
          'Rates apply from their effective time. Existing checkout quotes stay unchanged.',
      columns: const [
        'vehicle_class',
        'first_hour_minor',
        'next_hour_minor',
        'peak_multiplier_bps',
        'enabled',
      ],
      createLabel: 'Add pricing rule',
      onCreate: () => context.go(RoutePaths.adminCreatePricingRule),
      load: () => staffRows('pricing_rules', orderBy: 'effective_from'),
    );
  }
}
