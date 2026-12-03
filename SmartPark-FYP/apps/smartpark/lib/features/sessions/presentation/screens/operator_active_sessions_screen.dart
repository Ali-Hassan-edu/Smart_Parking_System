import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorActiveSessionsScreen extends StatelessWidget {
  const OperatorActiveSessionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Active sessions')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: staffRows(
          'parking_sessions',
          columns: 'id, phase, started_at, parked_at, slot_id, quoted_amount_minor',
          orderBy: 'started_at',
          limit: 100,
        ),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!.where((row) => row['phase'] != 'completed').toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Open sessions at facilities this operator can access.'),
              if (rows.isEmpty) const Text('No open sessions.'),
              for (final row in rows)
                ListTile(
                  title: Text('${row['phase']} · ${row['slot_id']}'),
                  subtitle: Text('Started ${row['started_at']} · quoted PKR ${((row['quoted_amount_minor'] as num?) ?? 0) / 100}'),
                ),
            ],
          );
        },
      ),
    );
  }
}