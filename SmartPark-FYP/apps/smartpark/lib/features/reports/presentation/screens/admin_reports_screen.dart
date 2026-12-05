import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/prediction/domain/historical_forecast.dart';
import 'package:smartpark/shared/export/report_kit.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String? _message;
  String? _facilityError;
  bool _loadingFacilities = true;
  String? _exporting;
  String? _facilityId;
  List<Map<String, dynamic>> _facilities = [];

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  Future<void> _loadFacilities() async {
    try {
      final rows = await staffRows(
        'facilities',
        columns: 'id, name',
        orderBy: 'name',
      );
      if (mounted) {
        setState(() {
          _facilities = rows;
          _facilityError = null;
          _loadingFacilities = false;
        });
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _facilityError = error.message;
          _loadingFacilities = false;
        });
      }
    }
  }

  Future<Map<String, dynamic>?> _operations() async {
    if (_facilityId == null) {
      return null;
    }
    return const StaffOperations().operationalReport(facilityId: _facilityId!);
  }

  Future<List<HourForecast>> _hours() async {
    final rows = await staffRows(
      'occupancy_snapshots',
      orderBy: 'observed_at',
      limit: 400,
    );
    return forecastByHour(rows);
  }

  String get _facilityName {
    final match = _facilities.where((item) => '${item['id']}' == _facilityId);
    return match.isEmpty ? 'All facilities' : '${match.first['name']}';
  }

  static int _int(Object? value) => value is num ? value.round() : int.tryParse('$value') ?? 0;

  static double _double(Object? value) => value is num ? value.toDouble() : double.tryParse('$value') ?? 0;

  static String _money(int minor) {
    final whole = (minor / 100).round().toString();
    return 'PKR ${whole.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
  }

  static String _hour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

  Future<ReportDocument> _document() async {
    final hours = await _hours();
    final operations = await _operations();
    final health = operations?['sensorHealth'] is Map
        ? Map<String, dynamic>.from(operations!['sensorHealth'] as Map)
        : <String, dynamic>{};
    final sensors = health.values.fold<int>(0, (sum, value) => sum + _int(value));
    final healthy = _int(health['healthy']);
    final occupied = _int(operations?['occupiedBays']);
    final total = _int(operations?['totalBays']);
    final sampled = hours.where((item) => item.samples > 0).toList();
    final busiest = sampled.isEmpty
        ? null
        : sampled.reduce((a, b) => b.occupied / (b.total == 0 ? 1 : b.total) > a.occupied / (a.total == 0 ? 1 : a.total) ? b : a);
    double share(HourForecast hour) => hour.total <= 0 ? 0 : hour.occupied / hour.total;
    return ReportDocument(
      title: 'Operations report',
      subtitle: _facilityName,
      period: operations == null ? 'Occupancy profile' : 'All recorded activity',
      generatedAt: DateTime.now(),
      kpis: [
        if (operations != null) ...[
          ReportKpi('Completed sessions', '${_int(operations['completedSessions'])}', hint: 'Finished parking visits'),
          ReportKpi('Revenue', _money(_int(operations['revenueMinor'])), hint: 'Demo wallet'),
          ReportKpi('Bookings', '${_int(operations['bookings'])}', hint: 'Reservations made'),
          ReportKpi(
            'Average stay',
            '${_double(operations['averageDurationMinutes']).round()} min',
            hint: 'Per completed session',
          ),
          ReportKpi(
            'Bays occupied now',
            '$occupied of $total',
            hint: total == 0 ? null : '${(occupied / total * 100).toStringAsFixed(0)}% full',
          ),
          ReportKpi(
            'Sensor health',
            sensors == 0 ? '-' : '$healthy of $sensors',
            hint: sensors == 0 ? 'No sensors' : 'Sensors reporting healthy',
          ),
        ],
        ReportKpi(
          'Busiest hour',
          busiest == null ? '-' : _hour(busiest.hour),
          hint: busiest == null ? 'No samples' : '${(share(busiest) * 100).toStringAsFixed(0)}% occupied',
        ),
        ReportKpi('Hours sampled', '${sampled.length} of 24', hint: 'Occupancy snapshots'),
      ],
      tables: [
        if (operations != null)
          ReportTable(
            title: 'Operations summary',
            sheetName: 'Operations',
            columns: const [
              ReportColumn('Measure', flex: 2),
              ReportColumn.number('Value', flex: 1.2),
              ReportColumn('Details', flex: 2),
            ],
            rows: [
              ['Completed sessions', '${_int(operations['completedSessions'])}', 'Parking visits that ended'],
              ['Revenue', _money(_int(operations['revenueMinor'])), 'Demo wallet, not a tax document'],
              ['Bookings', '${_int(operations['bookings'])}', 'Reservations created'],
              ['Average stay', '${_double(operations['averageDurationMinutes']).toStringAsFixed(1)} min', 'Completed sessions only'],
              ['Bays occupied now', '$occupied of $total', 'Live sensor state'],
              ['Demonstration snapshots', '${_int(operations['demonstrationSnapshots'])}', 'Simulated occupancy history'],
              ['Other observations', '${_int(operations['observedSnapshots'])}', 'Recorded from live activity'],
            ],
            values: [
              ['Completed sessions', _int(operations['completedSessions']), 'Parking visits that ended'],
              ['Revenue (PKR)', _int(operations['revenueMinor']) / 100, 'Demo wallet, not a tax document'],
              ['Bookings', _int(operations['bookings']), 'Reservations created'],
              ['Average stay (min)', double.parse(_double(operations['averageDurationMinutes']).toStringAsFixed(1)), 'Completed sessions only'],
              ['Bays occupied now', '$occupied of $total', 'Live sensor state'],
              ['Demonstration snapshots', _int(operations['demonstrationSnapshots']), 'Simulated occupancy history'],
              ['Other observations', _int(operations['observedSnapshots']), 'Recorded from live activity'],
            ],
          ),
        if (health.isNotEmpty)
          ReportTable(
            title: 'Sensor health',
            sheetName: 'Sensors',
            columns: const [
              ReportColumn('Status', flex: 2),
              ReportColumn.number('Sensors'),
              ReportColumn.number('Share', kind: CellKind.percent),
            ],
            rows: [
              for (final entry in health.entries)
                [
                  DateTimeUtils.words(entry.key),
                  '${_int(entry.value)}',
                  '${(sensors == 0 ? 0 : _int(entry.value) / sensors * 100).toStringAsFixed(1)}%',
                ],
            ],
            values: [
              for (final entry in health.entries)
                [
                  DateTimeUtils.words(entry.key),
                  _int(entry.value),
                  sensors == 0 ? 0.0 : _int(entry.value) / sensors,
                ],
            ],
            totals: ['Total', '$sensors', '100.0%'],
            totalValues: ['Total', sensors, 1.0],
          ),
        ReportTable(
          title: 'Hourly occupancy profile',
          sheetName: 'Occupancy by hour',
          description: 'Average bays occupied and free for each hour of the day, from demonstration history.',
          columns: const [
            ReportColumn('Hour', flex: 1.3),
            ReportColumn.number('Occupied bays', kind: CellKind.decimal),
            ReportColumn.number('Free bays', kind: CellKind.decimal),
            ReportColumn.number('Occupancy', kind: CellKind.percent),
            ReportColumn('Demand', align: ColumnAlign.center),
            ReportColumn.number('Samples', flex: 0.8),
          ],
          rows: [
            for (final hour in hours)
              [
                '${_hour(hour.hour)} – ${_hour((hour.hour + 1) % 24)}',
                hour.occupied.toStringAsFixed(1),
                hour.available.toStringAsFixed(1),
                '${(share(hour) * 100).toStringAsFixed(1)}%',
                DateTimeUtils.words(hour.demand),
                '${hour.samples}',
              ],
          ],
          values: [
            for (final hour in hours)
              [
                '${_hour(hour.hour)} – ${_hour((hour.hour + 1) % 24)}',
                double.parse(hour.occupied.toStringAsFixed(2)),
                double.parse(hour.available.toStringAsFixed(2)),
                double.parse(share(hour).toStringAsFixed(4)),
                DateTimeUtils.words(hour.demand),
                hour.samples,
              ],
          ],
        ),
      ],
      notes: const [
        'Demonstration occupancy is kept separate from application activity.',
        'Revenue uses the SmartPark demo wallet. This is not a tax document.',
      ],
    );
  }

  String get _fileStem {
    final safe = _facilityName.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').toLowerCase();
    return 'smartpark-operations-$safe-${DateTime.now().toIso8601String().substring(0, 10)}';
  }

  Future<void> _pdf() async {
    if (_exporting != null) return;
    setState(() {
      _exporting = 'PDF';
      _message = null;
    });
    try {
      final document = await _document();
      await Printing.sharePdf(bytes: await document.toPdf(), filename: '$_fileStem.pdf');
      if (mounted) setState(() => _message = 'PDF export opened.');
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) setState(() => _message = 'The PDF could not be exported.');
    } finally {
      if (mounted) setState(() => _exporting = null);
    }
  }

  Future<void> _excel() async {
    if (_exporting != null) return;
    setState(() {
      _exporting = 'Excel';
      _message = null;
    });
    try {
      final document = await _document();
      document.toExcel('$_fileStem.xlsx');
      if (mounted) setState(() => _message = 'Excel export downloaded.');
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'The workbook could not be exported.');
      }
    } finally {
      if (mounted) setState(() => _exporting = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Intelligence',
      title: 'Reports and exports',
      icon: Icons.description_outlined,
      description:
          'Export the hourly occupancy profile. Select a facility to include its completed sessions, simulated revenue, bookings, and sensor health.',
      child: AdminRecordSections(
        children: [
          AdminRecordPanel(
            title: 'Report scope',
            description:
                'The hourly profile uses the existing occupancy snapshots and is labelled as demonstration history.',
            child: _loadingFacilities
                ? const LinearProgressIndicator(
                    semanticsLabel: 'Loading facilities',
                  )
                : _facilityError != null
                ? Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(_facilityError!),
                      TextButton(
                        onPressed: () {
                          setState(() => _loadingFacilities = true);
                          _loadFacilities();
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  )
                : _facilities.isEmpty
                ? const Text(
                    'No facilities are available. The occupancy-only export is still available.',
                  )
                : DropdownButtonFormField<String>(
                    initialValue:
                        _facilities.any((item) => item['id'] == _facilityId)
                        ? _facilityId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Facility (optional)',
                    ),
                    hint: const Text('Occupancy profile only'),
                    items: [
                      const DropdownMenuItem<String>(
                        value: null,
                        child: Text('Occupancy profile only'),
                      ),
                      for (final item in _facilities)
                        DropdownMenuItem(
                          value: '${item['id']}',
                          child: Text(
                            '${item['name']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _exporting != null
                        ? null
                        : (value) => setState(() => _facilityId = value),
                  ),
          ),
          AdminRecordPanel(
            title: 'Download format',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    FilledButton.icon(
                      onPressed: _exporting == null ? _pdf : null,
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Export PDF'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _exporting == null ? _excel : null,
                      icon: const Icon(Icons.table_view_outlined),
                      label: const Text('Export Excel'),
                    ),
                  ],
                ),
                if (_exporting != null)
                  LinearProgressIndicator(
                    semanticsLabel: 'Preparing $_exporting',
                  ),
                if (_message != null)
                  Semantics(liveRegion: true, child: Text(_message!)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
