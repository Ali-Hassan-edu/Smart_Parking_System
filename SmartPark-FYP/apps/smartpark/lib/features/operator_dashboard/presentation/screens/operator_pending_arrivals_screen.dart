import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorPendingArrivalsScreen extends StatelessWidget {
  const OperatorPendingArrivalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Pending arrivals')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: staffRows(
          'bookings',
          columns: 'id, reference_code, status, scheduled_arrival_at, hold_deadline',
          orderBy: 'scheduled_arrival_at',
          limit: 200,
        ),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!.where((row) => row['status'] == 'confirmed').toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('These reservations are confirmed. Entry still needs the ticket code.'),
              TextButton(
                onPressed: () => context.go(RoutePaths.operatorVerifyTicket),
                child: const Text('Verify a ticket'),
              ),
              if (rows.isEmpty) const Text('No pending arrivals for the facilities you can operate.'),
              for (final row in rows)
                ListTile(
                  title: Text('${row['reference_code']}'),
                  subtitle: Text('Arrives ${row['scheduled_arrival_at']} · hold ${row['hold_deadline']}'),
                ),
            ],
          );
        },
      ),
    );
  }
}