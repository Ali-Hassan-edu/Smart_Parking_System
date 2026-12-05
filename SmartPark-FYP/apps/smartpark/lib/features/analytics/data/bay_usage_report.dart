import 'dart:typed_data';

import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/export/report_kit.dart';

enum UsagePeriod {
  day('Last day', Duration(days: 1)),
  week('Last week', Duration(days: 7)),
  month('Last month', Duration(days: 30)),
  quarter('Last 3 months', Duration(days: 90));

  const UsagePeriod(this.label, this.length);

  final String label;
  final Duration length;
}

class BayUsage {
  const BayUsage({
    required this.code,
    required this.type,
    required this.zone,
    required this.occupancy,
    required this.availability,
    required this.occupiedSeconds,
    required this.visits,
    required this.reservations,
    required this.revenueMinor,
    required this.lastOccupiedAt,
  });

  factory BayUsage.fromJson(Map<String, dynamic> json) => BayUsage(
    code: '${json['code'] ?? '-'}',
    type: '${json['type'] ?? '-'}',
    zone: '${json['zone'] ?? '-'}',
    occupancy: '${json['occupancy'] ?? '-'}',
    availability: '${json['availability'] ?? '-'}',
    occupiedSeconds: _int(json['occupiedSeconds']),
    visits: _int(json['visits']),
    reservations: _int(json['reservations']),
    revenueMinor: _int(json['revenueMinor']),
    lastOccupiedAt: DateTime.tryParse('${json['lastOccupiedAt']}')?.toLocal(),
  );

  final String code;
  final String type;
  final String zone;
  final String occupancy;
  final String availability;
  final int occupiedSeconds;
  final int visits;
  final int reservations;
  final int revenueMinor;
  final DateTime? lastOccupiedAt;

  bool get freeNow => occupancy == 'empty' && availability == 'available';
}

class HourUsage {
  const HourUsage(
    this.hour,
    this.occupiedSeconds,
    this.averageBays,
    this.peakBays,
  );

  final int hour;
  final int occupiedSeconds;
  final double averageBays;
  final double peakBays;
}

class DayUsage {
  const DayUsage(this.day, this.occupiedSeconds, this.visits);

  final DateTime day;
  final int occupiedSeconds;
  final int visits;
}

class BayUsageReport {
  const BayUsageReport({
    required this.facilityName,
    required this.period,
    required this.from,
    required this.to,
    required this.windowSeconds,
    required this.bays,
    required this.hours,
    required this.days,
  });

  factory BayUsageReport.fromJson(
    Map<String, dynamic> json, {
    required String facilityName,
    required UsagePeriod period,
  }) {
    final byHour = {
      for (final row in (json['hours'] as List? ?? const []).cast<Map>())
        _int(row['hour']): row,
    };
    return BayUsageReport(
      facilityName: facilityName,
      period: period,
      from: DateTime.parse('${json['from']}').toLocal(),
      to: DateTime.parse('${json['to']}').toLocal(),
      windowSeconds: _int(json['windowSeconds']),
      bays: [
        for (final row in (json['bays'] as List? ?? const []))
          BayUsage.fromJson(Map<String, dynamic>.from(row as Map)),
      ],
      hours: [
        for (var hour = 0; hour < 24; hour++)
          HourUsage(
            hour,
            _int(byHour[hour]?['occupiedSeconds']),
            _double(byHour[hour]?['averageBays']),
            _double(byHour[hour]?['peakBays']),
          ),
      ],
      days: [
        for (final row in (json['days'] as List? ?? const []).cast<Map>())
          DayUsage(
            DateTime.parse('${row['day']}'),
            _int(row['occupiedSeconds']),
            _int(row['visits']),
          ),
      ],
    );
  }

  final String facilityName;
  final UsagePeriod period;
  final DateTime from;
  final DateTime to;
  final int windowSeconds;
  final List<BayUsage> bays;
  final List<HourUsage> hours;
  final List<DayUsage> days;

  double utilization(BayUsage bay) => windowSeconds <= 0
      ? 0
      : (bay.occupiedSeconds / windowSeconds).clamp(0, 1);

  int get occupiedSeconds =>
      bays.fold(0, (sum, bay) => sum + bay.occupiedSeconds);
  int get visits => bays.fold(0, (sum, bay) => sum + bay.visits);
  int get reservations => bays.fold(0, (sum, bay) => sum + bay.reservations);
  int get revenueMinor => bays.fold(0, (sum, bay) => sum + bay.revenueMinor);
  int get freeNow => bays.where((bay) => bay.freeNow).length;

  /// Share of all bay-time that was occupied during the window.
  double get overallUtilization => bays.isEmpty || windowSeconds <= 0
      ? 0
      : occupiedSeconds / (bays.length * windowSeconds);

  /// Bays ordered from most to least used.
  List<BayUsage> get busiest => [...bays]
    ..sort((a, b) {
      final time = b.occupiedSeconds.compareTo(a.occupiedSeconds);
      if (time != 0) return time;
      final visits = b.visits.compareTo(a.visits);
      return visits != 0 ? visits : b.reservations.compareTo(a.reservations);
    });

  /// Bays that are free now, least used first.
  List<BayUsage> get mostAvailable =>
      busiest.reversed.where((bay) => bay.freeNow).toList();

  HourUsage? get peakHour {
    final used = hours.where((hour) => hour.occupiedSeconds > 0);
    if (used.isEmpty) return null;
    return used.reduce((a, b) => b.occupiedSeconds > a.occupiedSeconds ? b : a);
  }

  HourUsage? get quietestHour {
    if (hours.every((hour) => hour.occupiedSeconds == 0)) return null;
    return hours.reduce(
      (a, b) => b.occupiedSeconds < a.occupiedSeconds ? b : a,
    );
  }

  String get rangeLabel =>
      '${DateTimeUtils.formatDate(from)} ${DateTimeUtils.formatTime(from)} – '
      '${DateTimeUtils.formatDate(to)} ${DateTimeUtils.formatTime(to)}';

  String get fileStem {
    final safe = facilityName.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-');
    final stamp = to.toIso8601String().substring(0, 10);
    return 'smartpark-bay-usage-$safe-${period.name}-$stamp';
  }

  /// The report laid out for PDF and Excel.
  ReportDocument get document {
    final peak = peakHour;
    final quiet = quietestHour;
    const bayColumns = [
      ReportColumn('Bay', flex: 0.65),
      ReportColumn('Zone', flex: 1.5),
      ReportColumn('Type', flex: 1),
      ReportColumn('Status now', align: ColumnAlign.center, flex: 0.9),
      ReportColumn.number('Utilisation', flex: 0.95, kind: CellKind.percent),
      ReportColumn.number('Occupied', flex: 0.85, kind: CellKind.hours),
      ReportColumn.number('Visits', flex: 0.6),
      ReportColumn.number('Bookings', flex: 0.9),
      ReportColumn.number('Revenue', flex: 1.1, kind: CellKind.money),
    ];
    List<String> bayRow(BayUsage bay) => [
      bay.code,
      bay.zone,
      DateTimeUtils.words(bay.type),
      bay.freeNow ? 'Free' : DateTimeUtils.words(bay.occupancy),
      percent(utilization(bay)),
      hoursLabel(bay.occupiedSeconds),
      '${bay.visits}',
      '${bay.reservations}',
      money(bay.revenueMinor),
    ];
    List<Object?> bayValues(BayUsage bay) => [
      bay.code,
      bay.zone,
      DateTimeUtils.words(bay.type),
      bay.freeNow ? 'Free' : DateTimeUtils.words(bay.occupancy),
      _round4(utilization(bay)),
      _round(bay.occupiedSeconds / 3600),
      bay.visits,
      bay.reservations,
      bay.revenueMinor / 100,
    ];
    final ranked = busiest;
    return ReportDocument(
      title: 'Bay usage report',
      subtitle: facilityName,
      period: '${period.label}  ($rangeLabel)',
      generatedAt: DateTime.now(),
      kpis: [
        ReportKpi('Bays tracked', '${bays.length}', hint: '$freeNow free right now'),
        ReportKpi('Utilisation', percent(overallUtilization), hint: 'Share of bay time occupied'),
        ReportKpi('Occupied time', hoursLabel(occupiedSeconds), hint: 'All bays combined'),
        ReportKpi('Parking visits', '$visits', hint: '$reservations bookings'),
        ReportKpi('Revenue', money(revenueMinor), hint: 'Demo wallet'),
        ReportKpi(
          'Busiest hour',
          peak == null ? '-' : hourLabel(peak.hour),
          hint: peak == null ? 'No use recorded' : '${hoursLabel(peak.occupiedSeconds)} occupied',
        ),
        ReportKpi(
          'Quietest hour',
          quiet == null ? '-' : hourLabel(quiet.hour),
          hint: 'Pakistan time',
        ),
        ReportKpi(
          'Busiest bay',
          ranked.isEmpty || ranked.first.occupiedSeconds == 0 ? '-' : ranked.first.code,
          hint: ranked.isEmpty || ranked.first.occupiedSeconds == 0
              ? 'No use recorded'
              : percent(utilization(ranked.first)),
        ),
      ],
      tables: [
        ReportTable(
          title: 'Busiest bays',
          sheetName: 'Busiest bays',
          description: 'Top 10 bays by occupied time in the period.',
          columns: bayColumns,
          rows: [for (final bay in ranked.take(10)) bayRow(bay)],
          values: [for (final bay in ranked.take(10)) bayValues(bay)],
        ),
        ReportTable(
          title: 'Most available bays',
          sheetName: 'Most available',
          description: 'Bays that are free now, least used first.',
          columns: const [
            ReportColumn('Bay', flex: 0.8),
            ReportColumn('Zone', flex: 1.4),
            ReportColumn('Type'),
            ReportColumn.number('Utilisation', kind: CellKind.percent),
            ReportColumn('Last occupied', align: ColumnAlign.right, flex: 1.6),
          ],
          rows: [
            for (final bay in mostAvailable.take(10))
              [bay.code, bay.zone, DateTimeUtils.words(bay.type), percent(utilization(bay)), stamp(bay.lastOccupiedAt)],
          ],
          values: [
            for (final bay in mostAvailable.take(10))
              [bay.code, bay.zone, DateTimeUtils.words(bay.type), _round4(utilization(bay)), stamp(bay.lastOccupiedAt)],
          ],
        ),
        ReportTable(
          title: 'Busy hours',
          sheetName: 'Hours',
          description: 'Hour of day in Pakistan time. Bays in use are averaged over every day in the period.',
          columns: const [
            ReportColumn('Hour', flex: 0.8),
            ReportColumn.number('Occupied time', kind: CellKind.hours),
            ReportColumn.number('Average bays in use', kind: CellKind.decimal),
            ReportColumn.number('Peak bays in use', kind: CellKind.decimal),
            ReportColumn('Demand', align: ColumnAlign.center),
          ],
          rows: [
            for (final hour in hours)
              [
                '${hourLabel(hour.hour)} – ${hourLabel((hour.hour + 1) % 24)}',
                hoursLabel(hour.occupiedSeconds),
                hour.averageBays.toStringAsFixed(2),
                hour.peakBays.toStringAsFixed(2),
                _demand(hour),
              ],
          ],
          values: [
            for (final hour in hours)
              [
                '${hourLabel(hour.hour)} – ${hourLabel((hour.hour + 1) % 24)}',
                _round(hour.occupiedSeconds / 3600),
                _round(hour.averageBays),
                _round(hour.peakBays),
                _demand(hour),
              ],
          ],
        ),
        ReportTable(
          title: 'Daily trend',
          sheetName: 'Days',
          columns: const [
            ReportColumn('Day', flex: 1.4),
            ReportColumn.number('Occupied time', kind: CellKind.hours),
            ReportColumn.number('Visits'),
          ],
          rows: [
            for (final day in days)
              [DateTimeUtils.formatDate(day.day), hoursLabel(day.occupiedSeconds), '${day.visits}'],
          ],
          values: [
            for (final day in days)
              [DateTimeUtils.formatDate(day.day), _round(day.occupiedSeconds / 3600), day.visits],
          ],
          totals: [
            'Total',
            hoursLabel(days.fold<int>(0, (sum, day) => sum + day.occupiedSeconds)),
            '${days.fold<int>(0, (sum, day) => sum + day.visits)}',
          ],
          totalValues: [
            'Total',
            _round(days.fold<int>(0, (sum, day) => sum + day.occupiedSeconds) / 3600),
            days.fold<int>(0, (sum, day) => sum + day.visits),
          ],
        ),
        ReportTable(
          title: 'All bays',
          sheetName: 'All bays',
          description: 'Every bay, busiest first.',
          columns: bayColumns,
          rows: [for (final bay in ranked) bayRow(bay)],
          values: [for (final bay in ranked) bayValues(bay)],
          totals: [
            'Total',
            '${bays.length} bays',
            '',
            '$freeNow free',
            percent(overallUtilization),
            hoursLabel(occupiedSeconds),
            '$visits',
            '$reservations',
            money(revenueMinor),
          ],
          totalValues: [
            'Total',
            '${bays.length} bays',
            '',
            '$freeNow free',
            _round4(overallUtilization),
            _round(occupiedSeconds / 3600),
            visits,
            reservations,
            revenueMinor / 100,
          ],
        ),
      ],
      notes: const [
        'Measured from the recorded bay occupancy history. Test fixtures are excluded.',
        'Hours are shown in Pakistan time (PKT). Revenue comes from the demo wallet only.',
      ],
    );
  }

  String _demand(HourUsage hour) {
    if (bays.isEmpty || hour.occupiedSeconds == 0) return 'Quiet';
    final share = hour.averageBays / bays.length;
    if (share >= 0.7) return 'High';
    if (share >= 0.4) return 'Medium';
    return 'Low';
  }

  Future<Uint8List> toPdf() => document.toPdf();

  Future<List<int>?> toExcel() => document.toExcel('$fileStem.xlsx');

  Future<void> sharePdf() => document.sharePdf('$fileStem.pdf');

  static String percent(double value) => '${(value * 100).toStringAsFixed(1)}%';

  static String hourLabel(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  static String hoursLabel(int seconds) {
    if (seconds <= 0) return '0 min';
    if (seconds < 3600) return '${(seconds / 60).round()} min';
    return '${(seconds / 3600).toStringAsFixed(1)} h';
  }

  static String money(int minor) {
    final whole = (minor / 100).round().toString();
    final grouped = whole.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
    return 'PKR $grouped';
  }

  static String stamp(DateTime? value) => value == null
      ? 'Never in range'
      : '${DateTimeUtils.formatDate(value)} ${DateTimeUtils.formatTime(value)}';
}

Future<BayUsageReport> loadBayUsage({
  required String facilityId,
  required String facilityName,
  required UsagePeriod period,
}) {
  final to = DateTime.now().toUtc();
  final from = to.subtract(period.length);
  return SupabaseGateway.guard(() async {
    final result = await SupabaseGateway.requireClient().rpc(
      'admin_bay_usage',
      params: {
        'p_facility': facilityId,
        'p_from': from.toIso8601String(),
        'p_to': to.toIso8601String(),
      },
    );
    return BayUsageReport.fromJson(
      Map<String, dynamic>.from(result as Map),
      facilityName: facilityName,
      period: period,
    );
  });
}

int _int(Object? value) =>
    value is num ? value.round() : (num.tryParse('$value') ?? 0).round();

double _double(Object? value) =>
    value is num ? value.toDouble() : (double.tryParse('$value') ?? 0);

double _round(double value) => (value * 100).roundToDouble() / 100;

double _round4(double value) => (value * 10000).roundToDouble() / 10000;
