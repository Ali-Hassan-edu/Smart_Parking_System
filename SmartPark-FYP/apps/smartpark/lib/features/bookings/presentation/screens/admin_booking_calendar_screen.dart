import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminBookingCalendarScreen extends StatefulWidget {
  const AdminBookingCalendarScreen({super.key});

  @override
  State<AdminBookingCalendarScreen> createState() =>
      _AdminBookingCalendarScreenState();
}

class _AdminBookingCalendarScreenState
    extends State<AdminBookingCalendarScreen> {
  final Future<List<Map<String, dynamic>>> _future = staffRows(
    'bookings',
    columns:
        'id, reference_code, status, scheduled_arrival_at, scheduled_departure_at, slot_id',
    orderBy: 'scheduled_arrival_at',
    limit: 400,
  );
  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime _day = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
  );
  String _status = 'all';

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Parking operations',
      title: 'Booking calendar',
      icon: Icons.calendar_month_outlined,
      description:
          'Browse scheduled arrivals by month and select a day to see its reservations.',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.loading(title: 'Loading calendar…');
          }
          final arrivals = <DateTime, List<Map<String, dynamic>>>{};
          for (final row in snapshot.data!) {
            if (_status != 'all' && row['status'] != _status) continue;
            final arrival = DateTime.tryParse(
              '${row['scheduled_arrival_at']}',
            )?.toLocal();
            if (arrival != null) {
              arrivals
                  .putIfAbsent(DateUtils.dateOnly(arrival), () => [])
                  .add(row);
            }
          }
          final days = DateTime(_month.year, _month.month + 1, 0).day;
          final lead = _month.weekday - 1;
          final selected = arrivals[_day] ?? [];
          final theme = Theme.of(context);
          final colors = theme.colorScheme;
          final dateLabel = DateTimeUtils.formatDayHeading(_day);
          return AdminRecordSections(
            children: [
              AdminRecordPanel(
                title: 'Arrival status',
                child: AdminRecordFilters(
                  values: const [
                    'all',
                    'confirmed',
                    'checked_in',
                    'completed',
                    'cancelled',
                    'expired',
                  ],
                  selected: _status,
                  onChanged: (status) => setState(() => _status = status),
                ),
              ),
              AdminRecordPanel(
                child: Column(
                  spacing: AppSpacing.sm,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Previous month',
                          onPressed: () => setState(
                            () => _month = DateTime(
                              _month.year,
                              _month.month - 1,
                            ),
                          ),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Text(
                            DateTimeUtils.formatMonth(_month),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        IconButton(
                          tooltip: 'Next month',
                          onPressed: () => setState(
                            () => _month = DateTime(
                              _month.year,
                              _month.month + 1,
                            ),
                          ),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final short =
                            constraints.maxWidth < 380 ||
                            MediaQuery.textScalerOf(context).scale(12) > 16;
                        return Row(
                          children: [
                            for (final day in const [
                              'Mon',
                              'Tue',
                              'Wed',
                              'Thu',
                              'Fri',
                              'Sat',
                              'Sun',
                            ])
                              Expanded(
                                child: Text(
                                  short ? day[0] : day,
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                    GridView.builder(
                      primary: false,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 7,
                        mainAxisExtent:
                            MediaQuery.textScalerOf(context).scale(30) + 22,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                      ),
                      itemCount: lead + days,
                      itemBuilder: (context, index) {
                        if (index < lead) return const SizedBox.shrink();
                        final date = DateTime(
                          _month.year,
                          _month.month,
                          index - lead + 1,
                        );
                        return _CalendarDay(
                          date: date,
                          count: arrivals[date]?.length ?? 0,
                          selected: date == _day,
                          onTap: () => setState(() => _day = date),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Text(
                '$dateLabel · ${selected.length} ${selected.length == 1 ? 'reservation' : 'reservations'}',
                style: theme.textTheme.titleMedium,
              ),
              if (selected.isEmpty)
                const AdminRecordState.empty(
                  title: 'No reservations on this day',
                ),
              for (final row in selected)
                AdminRecordEntry(
                  key: ValueKey(row['id']),
                  icon: Icons.confirmation_number_outlined,
                  title: '${row['reference_code'] ?? 'Reservation'}',
                  description: _when(row),
                  details: [AdminRecordStatus(row['status'])],
                  onTap: () => context.go(
                    RoutePaths.adminReservationDetails.replaceFirst(
                      ':bookingId',
                      '${row['id']}',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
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

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = DateUtils.isSameDay(date, DateTime.now());
    final radius = BorderRadius.circular(8);
    final duration = adminRecordMotion(context);
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${DateTimeUtils.formatDayHeading(date)}${today ? ', today' : ''}, $count ${count == 1 ? 'reservation' : 'reservations'}',
      child: AnimatedContainer(
        duration: duration,
        curve: AdminConsoleTheme.easing,
        decoration: BoxDecoration(
          color: selected
              ? colors.secondaryContainer
              : colors.surfaceContainerLow,
          borderRadius: radius,
          border: Border.all(
            color: selected || today ? colors.primary : Colors.transparent,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashFactory: duration == Duration.zero
                ? NoSplash.splashFactory
                : null,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${date.day}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                  if (count > 0)
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$count',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: selected
                              ? colors.onSecondaryContainer
                              : colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
