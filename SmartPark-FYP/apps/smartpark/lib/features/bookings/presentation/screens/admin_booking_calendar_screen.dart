import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminBookingCalendarScreen extends StatefulWidget {
  const AdminBookingCalendarScreen({super.key});

  @override
  State<AdminBookingCalendarScreen> createState() => _AdminBookingCalendarScreenState();
}

class _AdminBookingCalendarScreenState extends State<AdminBookingCalendarScreen> {
  final Future<List<Map<String, dynamic>>> _future = staffRows(
    'bookings',
    columns: 'id, reference_code, status, scheduled_arrival_at, scheduled_departure_at, slot_id',
    orderBy: 'scheduled_arrival_at',
    limit: 400,
  );
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _day = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  String _status = 'all';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Reservation calendar')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final rows = snapshot.data!.where((row) => _status == 'all' || row['status'] == _status).toList();
          final first = DateTime(_month.year, _month.month);
          final days = DateTime(_month.year, _month.month + 1, 0).day;
          final lead = first.weekday - 1;
          final selected = rows.where((row) => _sameDay(DateTime.parse('${row['scheduled_arrival_at']}').toLocal(), _day)).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (final status in ['all', 'confirmed', 'checked_in', 'completed', 'cancelled', 'expired'])
                    ChoiceChip(
                      label: Text(status == 'all' ? 'All' : DateTimeUtils.words(status)),
                      selected: _status == status,
                      onSelected: (_) => setState(() => _status = status),
                    ),
                ],
              ),
              Row(
                children: [
                  IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)), icon: const Icon(Icons.chevron_left)),
                  Expanded(
                    child: Text(
                      DateTimeUtils.formatMonth(_month),
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
                    ),
                  ),
                  IconButton(onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)), icon: const Icon(Icons.chevron_right)),
                ],
              ),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, mainAxisExtent: 42),
                itemCount: lead + days,
                itemBuilder: (context, index) {
                  if (index < lead) {
                    return const SizedBox.shrink();
                  }
                  final date = DateTime(_month.year, _month.month, index - lead + 1);
                  final count = rows.where((row) => _sameDay(DateTime.parse('${row['scheduled_arrival_at']}').toLocal(), date)).length;
                  return InkWell(
                    onTap: () => setState(() => _day = date),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('${date.day}', style: TextStyle(fontWeight: date == _day ? FontWeight.w800 : FontWeight.w500)),
                        if (count > 0) Text('$count', style: const TextStyle(fontSize: 11, color: AppColors.secondary)),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              if (selected.isEmpty) const Text('No reservations on this day.'),
              for (final row in selected)
                ListTile(
                  title: Text('${row['reference_code']} · ${DateTimeUtils.words('${row['status']}')}'),
                  subtitle: Text(_when(row)),
                  onTap: () => context.go(RoutePaths.adminReservationDetails.replaceFirst(':bookingId', '${row['id']}')),
                ),
            ],
          );
        },
      ),
    );
  }

  bool _sameDay(DateTime left, DateTime right) {
    return left.year == right.year && left.month == right.month && left.day == right.day;
  }

  String _when(Map<String, dynamic> row) {
    final start = DateTime.tryParse('${row['scheduled_arrival_at']}');
    final end = DateTime.tryParse('${row['scheduled_departure_at']}');
    if (start == null || end == null) {
      return 'Time unavailable';
    }
    return '${DateTimeUtils.formatDate(start)} · ${DateTimeUtils.formatRange(start, end)}';
  }
}
