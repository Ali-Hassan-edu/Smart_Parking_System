import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/prediction/domain/historical_forecast.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/motion/screen_entrance.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class ParkingPredictionScreen extends StatelessWidget {
  const ParkingPredictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Busy hours'),
      ),
      body: const ForecastBody(),
    );
  }
}

class ForecastBody extends StatefulWidget {
  const ForecastBody({this.loadSnapshots, this.adminView = false, super.key});

  final Future<List<Map<String, dynamic>>> Function()? loadSnapshots;
  final bool adminView;

  @override
  State<ForecastBody> createState() => _ForecastBodyState();
}

class _ForecastBodyState extends State<ForecastBody> {
  static const _allFacilities = 'all';
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  int? _weekday;
  String _facilityId = _allFacilities;
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Map<String, dynamic>>> _load() =>
      widget.loadSnapshots?.call() ??
      staffRows(
        'occupancy_snapshots',
        columns:
            'facility_id, observed_at, occupied_count, available_count, source, facilities(name)',
        orderBy: 'observed_at',
        limit: 500,
      );

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: TextButton.icon(
              onPressed: () {
                final snapshots = _load();
                setState(() {
                  _future = snapshots;
                });
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Could not load parking history. Retry'),
            ),
          );
        }
        final all = snapshot.data ?? const <Map<String, dynamic>>[];
        final facilities = <String, String>{};
        for (final row in all) {
          final id = row['facility_id'] as String?;
          if (id == null) continue;
          final name = (row['facilities'] as Map?)?['name'] as String?;
          facilities.putIfAbsent(
            id,
            () => name ?? 'Facility ${facilities.length + 1}',
          );
        }
        final facilityId = facilities.containsKey(_facilityId)
            ? _facilityId
            : _allFacilities;
        final rows = all.where((row) {
          return facilityId == _allFacilities ||
              row['facility_id'] == facilityId;
        }).toList();
        final hours = forecastByHour(
          rows,
          weekday: _weekday,
        ).where((hour) => hour.samples > 0).toList();
        final window = recommendedWindow(hours);
        final sample = rows.where((row) {
          final observed = forecastLocalTime(row['observed_at']);
          return observed != null &&
              (_weekday == null || observed.weekday == _weekday);
        }).toList();
        final demo = sample
            .where((row) => row['source'] == 'demonstration')
            .length;
        final best = window.firstOrNull;
        final busiest = hours.isEmpty
            ? null
            : hours.reduce(
                (a, b) =>
                    (b.total <= 0 ? 0 : b.occupied / b.total) >
                        (a.total <= 0 ? 0 : a.occupied / a.total)
                    ? b
                    : a,
              );
        final token = '$facilityId-$_weekday';
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: widget.adminView ? 1000 : 720,
            ),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.lg * 2,
              ),
              children: [
                StaggeredEntrance(
                  index: 0,
                  child: HeroBanner(
                    eyebrow: widget.adminView ? 'Forecast' : 'Busy hours',
                    title: widget.adminView
                        ? 'Parking demand forecast'
                        : 'Plan around parking demand',
                    subtitle:
                        'Typical availability by hour in Pakistan time, from recorded history. Not a live count or a guarantee.',
                    icon: Icons.insights_rounded,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                StaggeredEntrance(
                  index: 1,
                  child: SectionCard(
                    title: 'Filter',
                    icon: Icons.filter_alt_outlined,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DropdownButtonFormField<String>(
                          key: ValueKey(facilityId),
                          initialValue: facilityId,
                          isExpanded: true,
                          borderRadius: BorderRadius.circular(16),
                          icon: const Icon(Icons.expand_more_rounded),
                          decoration: const InputDecoration(
                            labelText: 'Facility',
                            prefixIcon: Icon(Icons.local_parking_rounded),
                          ),
                          items: [
                            const DropdownMenuItem(
                              value: _allFacilities,
                              child: Text('All facilities'),
                            ),
                            for (final entry in facilities.entries)
                              DropdownMenuItem(
                                value: entry.key,
                                child: Text(
                                  entry.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: (value) => setState(
                            () => _facilityId = value ?? _allFacilities,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            _DayChip(
                              label: 'All days',
                              selected: _weekday == null,
                              onTap: () => setState(() => _weekday = null),
                            ),
                            for (var day = 1; day <= 7; day++)
                              _DayChip(
                                label: _days[day - 1],
                                selected: _weekday == day,
                                onTap: () => setState(() => _weekday = day),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (best == null)
                  const SectionCard(
                    child: Row(
                      children: [
                        Icon(
                          Icons.hourglass_empty_rounded,
                          color: AppColors.outline,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Not enough history for this selection. Try another day or facility.',
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  ScreenEntrance(
                    token: token,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Highlight(
                            title: 'Typically quietest',
                            time: _time(best.hour),
                            detail:
                                '${best.available.toStringAsFixed(1)} bays available on average',
                            color: AppColors.available,
                            icon: Icons.spa_outlined,
                          ),
                        ),
                        if (busiest != null && busiest.hour != best.hour) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: _Highlight(
                              title: 'Usually busiest',
                              time: _time(busiest.hour),
                              detail:
                                  '${busiest.available.toStringAsFixed(1)} bays free on average',
                              color: AppColors.occupied,
                              icon: Icons.local_fire_department_outlined,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (demo > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.science_outlined,
                            size: 16,
                            color: AppColors.secondaryText,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              demo == sample.length
                                  ? 'Based on demonstration data.'
                                  : '$demo of ${sample.length} observations are demonstration data.',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.secondaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  SectionCard(
                    title: 'Occupancy by hour',
                    icon: Icons.bar_chart_rounded,
                    child: _HourChart(key: ValueKey(token), hours: hours),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SectionCard(
                    title: 'Hourly patterns',
                    icon: Icons.view_list_rounded,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                    child: widget.adminView
                        ? LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = constraints.maxWidth >= 820
                                  ? 3
                                  : constraints.maxWidth >= 540
                                  ? 2
                                  : 1;
                              return Wrap(
                                spacing: 10,
                                children: [
                                  for (final hour in hours)
                                    SizedBox(
                                      width:
                                          (constraints.maxWidth -
                                              10 * (columns - 1)) /
                                          columns,
                                      child: _HourRow(hour: hour),
                                    ),
                                ],
                              );
                            },
                          )
                        : Column(
                            children: [
                              for (final (index, hour) in hours.indexed)
                                StaggeredEntrance(
                                  key: ValueKey('$token-${hour.hour}'),
                                  index: index,
                                  step: const Duration(milliseconds: 25),
                                  child: _HourRow(hour: hour),
                                ),
                            ],
                          ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

String _time(int hour) => '${hour.toString().padLeft(2, '0')}:00';

(String, Color) _demand(HourForecast hour) => switch (hour.demand) {
  'low' => ('Low demand', AppColors.available),
  'medium' => ('Moderate demand', AppColors.reserved),
  'high' => ('High demand', AppColors.occupied),
  _ => ('Not enough data', AppColors.offline),
};

class _DayChip extends StatelessWidget {
  const _DayChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Semantics(
        button: true,
        selected: selected,
        child: GestureDetector(
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.primaryText,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  const _Highlight({
    required this.title,
    required this.time,
    required this.detail,
    required this.color,
    required this.icon,
  });

  final String title;
  final String time;
  final String detail;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            time,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
          Text(
            detail,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated vertical bars of the average occupied share for each hour.
class _HourChart extends StatelessWidget {
  const _HourChart({required this.hours, super.key});

  final List<HourForecast> hours;

  @override
  Widget build(BuildContext context) {
    final byHour = {for (final hour in hours) hour.hour: hour};
    return Column(
      children: [
        SizedBox(
          height: 140,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var h = 0; h < 24; h++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1.5),
                    child: _Bar(hour: byHour[h], index: h),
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
                  h % 6 == 0 ? h.toString().padLeft(2, '0') : '',
                  softWrap: false,
                  overflow: TextOverflow.visible,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        const Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            _Legend(color: AppColors.available, label: 'Low'),
            _Legend(color: AppColors.reserved, label: 'Moderate'),
            _Legend(color: AppColors.occupied, label: 'High'),
            _Legend(color: AppColors.border, label: 'No data'),
          ],
        ),
      ],
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.hour, required this.index});

  final HourForecast? hour;
  final int index;

  @override
  Widget build(BuildContext context) {
    final value = hour;
    final share = value == null || value.total <= 0
        ? 0.0
        : (value.occupied / value.total).clamp(0.0, 1.0);
    final color = value == null ? AppColors.border : _demand(value).$2;
    return Tooltip(
      message: value == null
          ? '${_time(index)} · no data'
          : '${_time(index)} · ${(share * 100).round()}% occupied',
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value == null ? 0.06 : 0.06 + 0.94 * share),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : Duration(milliseconds: 500 + index * 25),
        curve: Curves.easeOutCubic,
        builder: (context, factor, _) => FractionallySizedBox(
          heightFactor: factor,
          alignment: Alignment.bottomCenter,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [color.withValues(alpha: 0.65), color],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: AppColors.secondaryText),
        ),
      ],
    );
  }
}

class _HourRow extends StatelessWidget {
  const _HourRow({required this.hour});

  final HourForecast hour;

  @override
  Widget build(BuildContext context) {
    final (label, color) = _demand(hour);
    final free = hour.total <= 0 ? 0.0 : hour.available / hour.total;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 4,
            children: [
              Text(
                _time(hour.hour),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: AppColors.primary,
                ),
              ),
              StatusBadge(label: label, color: color),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: free),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 7,
                backgroundColor: AppColors.surfaceLow,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${hour.available.toStringAsFixed(1)} bays free on average · ${hour.samples} ${hour.samples == 1 ? 'observation' : 'observations'}',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
