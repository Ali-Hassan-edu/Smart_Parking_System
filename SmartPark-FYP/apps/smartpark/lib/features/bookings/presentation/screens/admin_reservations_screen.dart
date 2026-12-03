import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminReservationsScreen extends StatefulWidget {
  const AdminReservationsScreen({super.key});

  @override
  State<AdminReservationsScreen> createState() => _AdminReservationsScreenState();
}

class _AdminReservationsScreenState extends State<AdminReservationsScreen> {
  final _search = TextEditingController();
  String _status = 'all';
  DateTime? _day;
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = staffRows(
      'bookings',
      columns: 'id, reference_code, status, scheduled_arrival_at, estimated_amount_minor, created_at',
      orderBy: 'created_at',
      limit: 200,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Reservations')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final query = _search.text.trim().toLowerCase();
          final rows = snapshot.data!.where((row) {
            if (_status != 'all' && row['status'] != _status) {
              return false;
            }
            if (_day != null) {
              final arrival = DateTime.tryParse('${row['scheduled_arrival_at']}')?.toLocal();
              if (arrival == null || arrival.year != _day!.year || arrival.month != _day!.month || arrival.day != _day!.day) {
                return false;
              }
            }
            if (query.isEmpty) {
              return true;
            }
            return '${row['reference_code']}'.toLowerCase().contains(query);
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              TextField(
                controller: _search,
                decoration: const InputDecoration(labelText: 'Search reference', prefixIcon: Icon(Icons.search)),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  for (final status in ['all', 'confirmed', 'checked_in', 'completed', 'cancelled', 'expired'])
                    ChoiceChip(
                      label: Text(status),
                      selected: _status == status,
                      onSelected: (_) => setState(() => _status = status),
                    ),
                  ActionChip(
                    label: Text(_day == null ? 'Any date' : '${_day!.year}-${_day!.month}-${_day!.day}'),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        firstDate: DateTime.now().subtract(const Duration(days: 365)),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      setState(() => _day = picked);
                    },
                  ),
                  if (_day != null)
                    ActionChip(label: const Text('Clear date'), onPressed: () => setState(() => _day = null)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('${rows.length} reservations'),
              for (final row in rows)
                ListTile(
                  title: Text('${row['reference_code']} · ${row['status']}'),
                  subtitle: Text('${row['scheduled_arrival_at']}'),
                  trailing: Text('PKR ${((row['estimated_amount_minor'] as num?) ?? 0) / 100}'),
                  onTap: () => context.go(
                    RoutePaths.adminReservationDetails.replaceFirst(':bookingId', '${row['id']}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
