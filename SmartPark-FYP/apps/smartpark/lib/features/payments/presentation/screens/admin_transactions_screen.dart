import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';

class AdminTransactionsScreen extends StatelessWidget {
  const AdminTransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StaffRecordsPage(
      title: 'Transactions',
      adminSection: 'Billing',
      adminIcon: Icons.receipt_long_outlined,
      subtitle:
          'Simulated wallet activity. Amounts are shown in Pakistani rupees.',
      columns: const ['kind', 'direction', 'amount_minor', 'created_at'],
      load: () => staffRows('wallet_transactions', orderBy: 'created_at'),
    );
  }
}
