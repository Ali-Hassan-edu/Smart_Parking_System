import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminAlertsScreen extends StatefulWidget {
  const AdminAlertsScreen({super.key});

  @override
  State<AdminAlertsScreen> createState() => _AdminAlertsScreenState();
}

class _AdminAlertsScreenState extends State<AdminAlertsScreen> {
  String _severity = 'all';
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = staffRows('alerts', orderBy: 'created_at');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Alerts')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!.where((row) => _severity == 'all' || row['severity'] == _severity).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final severity in ['all', 'info', 'warning', 'critical'])
                    ChoiceChip(
                      label: Text(severity),
                      selected: _severity == severity,
                      onSelected: (_) => setState(() => _severity = severity),
                    ),
                ],
              ),
              for (final row in rows)
                ListTile(
                  title: Text('${row['severity']} · ${row['kind']} · ${row['status']}'),
                  subtitle: Text('${row['message']}'),
                  onTap: () => context.go(
                    RoutePaths.adminAlertDetails.replaceFirst(':alertId', '${row['id']}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}