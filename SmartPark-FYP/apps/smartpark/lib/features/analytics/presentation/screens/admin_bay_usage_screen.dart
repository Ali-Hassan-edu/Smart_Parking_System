import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/analytics/data/bay_usage_report.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class AdminBayUsageScreen extends StatefulWidget {
  const AdminBayUsageScreen({super.key});

  @override
  State<AdminBayUsageScreen> createState() => _AdminBayUsageScreenState();
}

enum _Sort { busiest, available, code, reservations }

class _AdminBayUsageScreenState extends State<AdminBayUsageScreen> {
  List<Map<String, dynamic>> _facilities = const [];
  String? _facilityId;
  UsagePeriod _period = UsagePeriod.week;
  BayUsageReport? _report;
  String? _error;
  bool _loading = true;
  String? _exporting;
  _Sort _sort = _Sort.busiest;
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      final rows = await staffRows(
        'facilities',
        columns: 'id, name',
        orderBy: 'name',
      );
      if (!mounted) return;
      setState(() {
        _facilities = rows;
        _facilityId = rows.firstOrNull?['id'] as String?;
      });
      if (_facilityId == null) {
        setState(() => _loading = false);
      } else {
        await _load();
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _loading = false;
        });
      }
    }
  }

  String get _facilityName =>
      '${_facilities.firstWhere((row) => row['id'] == _facilityId, orElse: () => const {'name': 'Facility'})['name']}';

  Future<void> _load() async {
    final facilityId = _facilityId;
    if (facilityId == null) return;
    final request = ++_request;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final report = await loadBayUsage(
        facilityId: facilityId,
        facilityName: _facilityName,
        period: _period,
      );
      if (mounted && request == _request) {
        setState(() => _report = report);
      }
    } on ApiException catch (error) {
      if (mounted && request == _request) {
        setState(() => _error = error.message);
      }
    } catch (_) {
      if (mounted && request == _request) {
        setState(() => _error = 'Could not load bay usage. Try again.');
      }
    } finally {
      if (mounted && request == _request) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _export(String kind) async {
    final report = _report;
    if (report == null || _exporting != null) return;
    setState(() => _exporting = kind);
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (kind == 'PDF') {
        await Printing.sharePdf(
          bytes: await report.toPdf(),
          filename: '${report.fileStem}.pdf',
        );
      } else {
        report.toExcel();
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            '$kind export of ${report.period.label.toLowerCase()} requested.',
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text('The $kind export could not be created.')),
      );
    } finally {
      if (mounted) setState(() => _exporting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final ready = report != null && !_loading;
    return AdminRecordsWorkspace(
      section: 'Intelligence',
      title: 'Bay usage',
      icon: Icons.stacked_bar_chart_rounded,
      description:
          'Which bays are busiest, which stay free, and when the yard fills up. Measured from recorded sensor history.',
      actions: [
        _ExportButton(
          label: 'Export PDF',
          icon: Icons.picture_as_pdf_outlined,
          busy: _exporting == 'PDF',
          onPressed: ready && _exporting == null ? () => _export('PDF') : null,
        ),
        _ExportButton(
          label: 'Export Excel',
          icon: Icons.table_view_outlined,
          busy: _exporting == 'Excel',
          outlined: true,
          onPressed: ready && _exporting == null
              ? () => _export('Excel')
              : null,
        ),
      ],
      child: AdminRecordSections(
        children: [
          AdminRecordPanel(
            title: 'Report window',
            child: Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.sm,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 280,
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(_facilityId),
                    initialValue: _facilityId,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Facility',
                      prefixIcon: Icon(Icons.local_parking_rounded),
                    ),
                    items: [
                      for (final row in _facilities)
                        DropdownMenuItem(
                          value: '${row['id']}',
                          child: Text(
                            '${row['name']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _loading
                        ? null
                        : (value) {
                            setState(() => _facilityId = value);
                            _load();
                          },
                  ),
                ),
                _PeriodSelector(
                  value: _period,
                  onChanged: (period) {
                    setState(() => _period = period);
                    _load();
                  },
                ),
                if (report != null)
                  Text(
                    report.rangeLabel,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: _loading
                ? const ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(4)),
                    child: LinearProgressIndicator(minHeight: 3),
                  )
                : const SizedBox(width: double.infinity),
          ),
          if (_error != null)
            AdminRecordState.error(
              message: _error,
              action: TextButton(
                onPressed: _load,
                child: const Text('Try again'),
              ),
            )
          else if (!_loading && _facilities.isEmpty)
            const AdminRecordState.empty(title: 'There are no facilities yet.')
          else if (report != null)
            ..._body(report),
        ],
      ),
    );
  }

  List<Widget> _body(BayUsageReport report) {
    final token = '${report.period.name}-${report.facilityName}-${report.to}';
    final peak = report.peakHour;
    final quiet = report.quietestHour;
    final busiest = report.busiest.take(5).toList();
    final available = report.mostAvailable.take(5).toList();
    var order = 0;
    Widget step(Widget child) => StaggeredEntrance(
      key: ValueKey('$token-$order'),
      index: order++,
      child: child,
    );
    return [
      step(
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 1000
                ? 6
                : constraints.maxWidth >= 640
                ? 3
                : 2;
            final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final kpi in [
                  _KpiData(
                    'Utilisation',
                    report.overallUtilization * 100,
                    (v) => '${v.toStringAsFixed(1)}%',
                    Icons.donut_large_rounded,
                    AppColors.accent,
                  ),
                  _KpiData(
                    'Occupied time',
                    report.occupiedSeconds.toDouble(),
                    (v) => BayUsageReport.hoursLabel(v.round()),
                    Icons.timelapse_rounded,
                    AppColors.primary,
                  ),
                  _KpiData(
                    'Visits',
                    report.visits.toDouble(),
                    (v) => v.round().toString(),
                    Icons.directions_car_filled_outlined,
                    AppColors.specialSlot,
                  ),
                  _KpiData(
                    'Reservations',
                    report.reservations.toDouble(),
                    (v) => v.round().toString(),
                    Icons.event_available_outlined,
                    AppColors.reserved,
                  ),
                  _KpiData(
                    'Free now',
                    report.freeNow.toDouble(),
                    (v) => '${v.round()} / ${report.bays.length}',
                    Icons.local_parking_rounded,
                    AppColors.available,
                  ),
                  _KpiData(
                    'Revenue',
                    report.revenueMinor / 100,
                    (v) => 'PKR ${v.toStringAsFixed(0)}',
                    Icons.payments_outlined,
                    AppColors.secondary,
                  ),
                ])
                  SizedBox(
                    width: width,
                    child: _KpiTile(data: kpi),
                  ),
              ],
            );
          },
        ),
      ),
      step(
        AdminRecordPanel(
          title: 'Busy hours',
          description:
              'Average bays in use for each hour of the day, Pakistan time.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _Pill(
                    icon: Icons.local_fire_department_outlined,
                    color: AppColors.occupied,
                    text: peak == null
                        ? 'No occupancy recorded'
                        : 'Busiest ${BayUsageReport.hourLabel(peak.hour)} · ${peak.averageBays.toStringAsFixed(2)} bays avg',
                  ),
                  if (quiet != null)
                    _Pill(
                      icon: Icons.spa_outlined,
                      color: AppColors.available,
                      text:
                          'Quietest ${BayUsageReport.hourLabel(quiet.hour)} · ${quiet.averageBays.toStringAsFixed(2)} bays avg',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _HourBars(key: ValueKey('hours-$token'), report: report),
            ],
          ),
        ),
      ),
      step(
        LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 820;
            final left = _RankPanel(
              title: 'Busiest bays',
              icon: Icons.trending_up_rounded,
              color: AppColors.occupied,
              empty: 'No bay was occupied in this window.',
              bays: [
                for (final bay in busiest)
                  if (bay.occupiedSeconds > 0 || bay.reservations > 0) bay,
              ],
              report: report,
            );
            final right = _RankPanel(
              title: 'Most available now',
              icon: Icons.event_seat_outlined,
              color: AppColors.available,
              empty: 'No bay is free right now.',
              bays: available,
              report: report,
            );
            return wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: left),
                      const SizedBox(width: 16),
                      Expanded(child: right),
                    ],
                  )
                : Column(children: [left, const SizedBox(height: 16), right]);
          },
        ),
      ),
      step(
        AdminRecordPanel(
          title: 'Daily trend',
          description: 'Occupied bay-hours and visits per day.',
          child: _DayBars(key: ValueKey('days-$token'), report: report),
        ),
      ),
      step(
        AdminRecordPanel(
          title: 'All bays',
          description:
              'Utilisation is the share of the window each bay was occupied.',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (sort, label) in const [
                    (_Sort.busiest, 'Busiest first'),
                    (_Sort.available, 'Least used first'),
                    (_Sort.reservations, 'Most reserved'),
                    (_Sort.code, 'Bay code'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _sort == sort,
                      onSelected: (_) => setState(() => _sort = sort),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              _BayTable(report: report, rows: _sorted(report)),
            ],
          ),
        ),
      ),
    ];
  }

  List<BayUsage> _sorted(BayUsageReport report) => switch (_sort) {
    _Sort.busiest => report.busiest,
    _Sort.available => report.busiest.reversed.toList(),
    _Sort.code => [...report.bays]..sort((a, b) => a.code.compareTo(b.code)),
    _Sort.reservations => [
      ...report.bays,
    ]..sort((a, b) => b.reservations.compareTo(a.reservations)),
  };
}

class _ExportButton extends StatelessWidget {
  const _ExportButton({
    required this.label,
    required this.icon,
    required this.busy,
    required this.onPressed,
    this.outlined = false,
  });

  final String label;
  final IconData icon;
  final bool busy;
  final bool outlined;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final leading = busy
        ? const SizedBox.square(
            dimension: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(icon, size: 18);
    return PressableScale(
      onTap: onPressed,
      child: outlined
          ? OutlinedButton.icon(
              onPressed: onPressed,
              icon: leading,
              label: Text(busy ? 'Preparing…' : label),
            )
          : FilledButton.icon(
              onPressed: onPressed,
              icon: leading,
              label: Text(busy ? 'Preparing…' : label),
            ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.value, required this.onChanged});

  final UsagePeriod value;
  final ValueChanged<UsagePeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Wrap(
        spacing: 2,
        runSpacing: 2,
        children: [
          for (final period in UsagePeriod.values)
            PressableScale(
              onTap: () => onChanged(period),
              child: Semantics(
                button: true,
                selected: period == value,
                child: GestureDetector(
                  onTap: () => onChanged(period),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: period == value
                          ? colors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 220),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: period == value
                            ? colors.onPrimary
                            : colors.onSurface,
                      ),
                      child: Text(period.label),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _KpiData {
  const _KpiData(this.label, this.value, this.format, this.icon, this.color);

  final String label;
  final double value;
  final String Function(double) format;
  final IconData icon;
  final Color color;
}

class _KpiTile extends StatelessWidget {
  const _KpiTile({required this.data});

  final _KpiData data;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A0B1C30),
            blurRadius: 14,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: data.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(data.icon, size: 18, color: data.color),
          ),
          const SizedBox(height: 12),
          AnimatedNumber(
            value: data.value,
            format: data.format,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            data.label,
            style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _HourBars extends StatelessWidget {
  const _HourBars({required this.report, super.key});

  final BayUsageReport report;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final top = report.hours.fold<double>(
      0,
      (max, hour) => hour.averageBays > max ? hour.averageBays : max,
    );
    final peak = report.peakHour?.hour;
    return Column(
      children: [
        SizedBox(
          height: 180,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final hour in report.hours)
                Expanded(
                  child: Tooltip(
                    message:
                        '${BayUsageReport.hourLabel(hour.hour)} · ${hour.averageBays.toStringAsFixed(2)} bays avg · peak ${hour.peakBays.toStringAsFixed(2)}',
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end: top <= 0
                              ? 0.03
                              : 0.03 + 0.97 * hour.averageBays / top,
                        ),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : Duration(milliseconds: 450 + hour.hour * 20),
                        curve: Curves.easeOutCubic,
                        builder: (context, factor, _) => FractionallySizedBox(
                          heightFactor: factor,
                          alignment: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(5),
                              ),
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: hour.hour == peak
                                    ? const [
                                        Color(0xFFE57373),
                                        AppColors.occupied,
                                      ]
                                    : hour.occupiedSeconds == 0
                                    ? [
                                        colors.outlineVariant,
                                        colors.outlineVariant,
                                      ]
                                    : const [
                                        Color(0xFF5FB8B2),
                                        AppColors.accent,
                                      ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var h = 0; h < 24; h++)
              Expanded(
                child: Text(
                  h % 3 == 0 ? h.toString().padLeft(2, '0') : '',
                  textAlign: TextAlign.center,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayBars extends StatelessWidget {
  const _DayBars({required this.report, super.key});

  final BayUsageReport report;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final days = report.days;
    if (days.isEmpty) return const Text('No days in this window.');
    final top = days.fold<int>(
      0,
      (max, day) => day.occupiedSeconds > max ? day.occupiedSeconds : max,
    );
    final labelEvery = (days.length / 10).ceil().clamp(1, 30);
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (index, day) in days.indexed)
                Expanded(
                  child: Tooltip(
                    message:
                        '${MaterialLocalizations.of(context).formatMediumDate(day.day)} · ${BayUsageReport.hoursLabel(day.occupiedSeconds)} · ${day.visits} visits',
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: days.length > 40 ? 0.5 : 3,
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(
                          begin: 0,
                          end: top <= 0
                              ? 0.03
                              : 0.03 + 0.97 * day.occupiedSeconds / top,
                        ),
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : Duration(
                                milliseconds: 450 + (index * 8).clamp(0, 400),
                              ),
                        curve: Curves.easeOutCubic,
                        builder: (context, factor, _) => FractionallySizedBox(
                          heightFactor: factor,
                          alignment: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: day.occupiedSeconds == 0
                                  ? colors.outlineVariant
                                  : AppColors.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final (index, day) in days.indexed)
              Expanded(
                child: Text(
                  index % labelEvery == 0
                      ? '${day.day.day}/${day.day.month}'
                      : '',
                  textAlign: TextAlign.center,
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: TextStyle(
                    fontSize: 10,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _RankPanel extends StatelessWidget {
  const _RankPanel({
    required this.title,
    required this.icon,
    required this.color,
    required this.empty,
    required this.bays,
    required this.report,
  });

  final String title;
  final IconData icon;
  final Color color;
  final String empty;
  final List<BayUsage> bays;
  final BayUsageReport report;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AdminRecordPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bays.isEmpty)
            Text(empty, style: TextStyle(color: colors.onSurfaceVariant))
          else
            for (final (index, bay) in bays.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: index == 0
                          ? color
                          : color.withValues(alpha: 0.15),
                      child: Text(
                        '${index + 1}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: index == 0 ? Colors.white : color,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 56,
                      child: Text(
                        bay.code,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: report.utilization(bay)),
                          duration: const Duration(milliseconds: 700),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) =>
                              LinearProgressIndicator(
                                value: value == 0 ? 0.01 : value,
                                minHeight: 8,
                                color: color,
                                backgroundColor: colors.surfaceContainerLow,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 128,
                      child: Text(
                        '${BayUsageReport.percent(report.utilization(bay))} · ${bay.visits} visits',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

class _BayTable extends StatelessWidget {
  const _BayTable({required this.report, required this.rows});

  final BayUsageReport report;
  final List<BayUsage> rows;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const headers = [
      ('Bay', false),
      ('Zone', false),
      ('Type', false),
      ('Now', false),
      ('Utilisation', true),
      ('Occupied', true),
      ('Visits', true),
      ('Reservations', true),
      ('Revenue', true),
      ('Last occupied', false),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: const WidgetStatePropertyAll(AppColors.primary),
          headingTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
            fontSize: 12,
          ),
          dataRowMinHeight: 44,
          dataRowMaxHeight: 52,
          columnSpacing: 22,
          columns: [
            for (final (label, numeric) in headers)
              DataColumn(label: Text(label), numeric: numeric),
          ],
          rows: [
            for (final (index, bay) in rows.indexed)
              DataRow(
                color: WidgetStatePropertyAll(
                  index.isEven ? colors.surface : colors.surfaceContainerLow,
                ),
                cells: [
                  DataCell(
                    Text(
                      bay.code,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                  DataCell(Text(bay.zone)),
                  DataCell(Text(bay.type)),
                  DataCell(_NowBadge(bay: bay)),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 60,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: report.utilization(bay),
                              minHeight: 6,
                              color: AppColors.accent,
                              backgroundColor: colors.surfaceContainerLow,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(BayUsageReport.percent(report.utilization(bay))),
                      ],
                    ),
                  ),
                  DataCell(
                    Text(BayUsageReport.hoursLabel(bay.occupiedSeconds)),
                  ),
                  DataCell(Text('${bay.visits}')),
                  DataCell(Text('${bay.reservations}')),
                  DataCell(Text(BayUsageReport.money(bay.revenueMinor))),
                  DataCell(Text(BayUsageReport.stamp(bay.lastOccupiedAt))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _NowBadge extends StatelessWidget {
  const _NowBadge({required this.bay});

  final BayUsage bay;

  @override
  Widget build(BuildContext context) {
    final (label, color) = bay.freeNow
        ? ('Free', AppColors.available)
        : bay.occupancy == 'occupied'
        ? ('Occupied', AppColors.occupied)
        : ('Unavailable', AppColors.offline);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
