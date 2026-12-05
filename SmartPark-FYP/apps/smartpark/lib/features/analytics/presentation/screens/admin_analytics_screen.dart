import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  List<Map<String, dynamic>> _facilities = [];
  String? _facilityId;
  DateTime? _from;
  DateTime? _to;
  Map<String, dynamic>? _report;
  String? _message;
  String? _facilityError;
  bool _loadingFacilities = true;
  var _loading = false;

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

  Future<void> _load() async {
    if (_loading) return;
    if (_facilityId == null ||
        (_from != null && _to != null && _from!.isAfter(_to!))) {
      setState(
        () => _message = _facilityId == null
            ? 'Choose a facility.'
            : 'The end date must be on or after the start date.',
      );
      return;
    }
    setState(() => _loading = true);
    try {
      final report = await const StaffOperations().operationalReport(
        facilityId: _facilityId!,
        from: _from,
        to: _to,
      );
      if (!mounted) return;
      setState(() {
        _report = report;
        _message = null;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final bookings = report?['bookings'] is Map
        ? Map<String, dynamic>.from(report!['bookings'] as Map)
        : const <String, dynamic>{};
    final health = report?['sensorHealth'] is Map
        ? Map<String, dynamic>.from(report!['sensorHealth'] as Map)
        : const <String, dynamic>{};
    final total = (report?['totalBays'] as num?)?.toInt() ?? 0;
    final occupied = (report?['occupiedBays'] as num?)?.toInt() ?? 0;
    return AdminRecordsWorkspace(
      section: 'Intelligence',
      title: 'Operations analytics',
      icon: Icons.insights_outlined,
      description:
          'Review parking activity by facility. Demonstration snapshots are labelled separately from observed activity.',
      child: AdminRecordSections(
        children: [
          AdminRecordPanel(
            title: 'Report filters',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                if (_loadingFacilities)
                  const LinearProgressIndicator(
                    semanticsLabel: 'Loading facilities',
                  )
                else if (_facilityError != null)
                  AdminRecordState.error(
                    message: _facilityError!,
                    action: TextButton(
                      onPressed: () {
                        setState(() => _loadingFacilities = true);
                        _loadFacilities();
                      },
                      child: const Text('Try again'),
                    ),
                  )
                else if (_facilities.isEmpty)
                  const Text('No facilities are available for this account.')
                else
                  DropdownButtonFormField<String>(
                    initialValue:
                        _facilities.any((item) => item['id'] == _facilityId)
                        ? _facilityId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Facility'),
                    items: [
                      for (final item in _facilities)
                        DropdownMenuItem(
                          value: '${item['id']}',
                          child: Text(
                            '${item['name']}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _loading
                        ? null
                        : (value) => setState(() => _facilityId = value),
                  ),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    ActionChip(
                      label: Text(
                        _from == null
                            ? 'Start date'
                            : 'From ${DateTimeUtils.formatDate(_from!)}',
                      ),
                      onPressed: _loading
                          ? null
                          : () async {
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 365),
                                ),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 1),
                                ),
                              );
                              if (mounted && picked != null) {
                                setState(() => _from = picked);
                              }
                            },
                    ),
                    ActionChip(
                      label: Text(
                        _to == null
                            ? 'End date'
                            : 'To ${DateTimeUtils.formatDate(_to!)}',
                      ),
                      onPressed: _loading
                          ? null
                          : () async {
                              final picked = await showDatePicker(
                                context: context,
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 365),
                                ),
                                lastDate: DateTime.now().add(
                                  const Duration(days: 30),
                                ),
                              );
                              if (mounted && picked != null) {
                                setState(() => _to = picked);
                              }
                            },
                    ),
                    if (_from != null || _to != null)
                      TextButton(
                        onPressed: _loading
                            ? null
                            : () => setState(() {
                                _from = null;
                                _to = null;
                              }),
                        child: const Text('Clear dates'),
                      ),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton.icon(
                    onPressed: _loading || _facilities.isEmpty ? null : _load,
                    icon: const Icon(Icons.bar_chart),
                    label: Text(_loading ? 'Loading…' : 'Load report'),
                  ),
                ),
                if (_message != null)
                  Semantics(liveRegion: true, child: Text(_message!)),
              ],
            ),
          ),
          if (_loading)
            const LinearProgressIndicator(semanticsLabel: 'Loading report'),
          if (report != null) ...[
            AdminRecordPanel(
              title: 'Parking activity',
              child: AdminRecordFields(
                children: [
                  _Metric(
                    'Completed sessions',
                    '${report['completedSessions'] ?? 0}',
                  ),
                  _Metric(
                    'Simulated revenue',
                    'PKR ${(((report['revenueMinor'] as num?) ?? 0) / 100).toStringAsFixed(2)}',
                  ),
                  _Metric(
                    'Average duration',
                    '${((report['averageDurationMinutes'] as num?) ?? 0).toStringAsFixed(1)} min',
                  ),
                  _Metric('Currently occupied', '$occupied / $total bays'),
                ],
              ),
            ),
            AdminRecordPanel(
              title: 'Bookings and sensors',
              child: AdminRecordFields(
                children: [
                  _Metric('Bookings', _breakdown(bookings)),
                  _Metric(
                    'Cancellations and no-shows',
                    '${bookings['cancelled'] ?? 0} cancelled · ${bookings['expired'] ?? 0} expired',
                  ),
                  _Metric('Sensor health', _breakdown(health)),
                  _Metric(
                    'Snapshot sources',
                    '${report['demonstrationSnapshots'] ?? 0} demonstration · ${report['observedSnapshots'] ?? 0} observed',
                  ),
                ],
              ),
            ),
          ] else if (!_loading && _facilityError == null)
            const AdminRecordState.empty(
              title: 'No report loaded',
              message:
                  'Choose a facility and load a report to see its metrics.',
            ),
        ],
      ),
    );
  }
}

String _breakdown(Map<String, dynamic> rows) => rows.isEmpty
    ? 'No records'
    : rows.entries
          .map((entry) => '${DateTimeUtils.words(entry.key)}: ${entry.value}')
          .join(' · ');

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    subtitle: Text(value),
  );
}
