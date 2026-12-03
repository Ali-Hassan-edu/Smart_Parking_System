import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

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
  var _loading = false;

  @override
  void initState() {
    super.initState();
    staffRows('facilities', columns: 'id, name', orderBy: 'name').then((rows) {
      if (mounted) {
        setState(() => _facilities = rows);
      }
    });
  }

  Future<void> _load() async {
    if (_facilityId == null) {
      setState(() => _message = 'Choose a facility.');
      return;
    }
    setState(() => _loading = true);
    try {
      final report = await const StaffOperations().operationalReport(
        facilityId: _facilityId!,
        from: _from,
        to: _to,
      );
      setState(() {
        _report = report;
        _message = null;
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final bookings = report?['bookings'] is Map ? Map<String, dynamic>.from(report!['bookings'] as Map) : const <String, dynamic>{};
    final health = report?['sensorHealth'] is Map ? Map<String, dynamic>.from(report!['sensorHealth'] as Map) : const <String, dynamic>{};
    final total = (report?['totalBays'] as num?)?.toInt() ?? 0;
    final occupied = (report?['occupiedBays'] as num?)?.toInt() ?? 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Analytics')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('Completed sessions, payments, and bookings below are application records. Snapshot counts separate seeded demonstration history from other observations.'),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
            decoration: const InputDecoration(labelText: 'Facility'),
            items: [for (final item in _facilities) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
            onChanged: (value) => setState(() => _facilityId = value),
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              ActionChip(
                label: Text(_from == null ? 'From' : '${_from!.toLocal()}'.split('.').first),
                onPressed: () async {
                  final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 1)));
                  setState(() => _from = picked);
                },
              ),
              ActionChip(
                label: Text(_to == null ? 'To' : '${_to!.toLocal()}'.split('.').first),
                onPressed: () async {
                  final picked = await showDatePicker(context: context, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 30)));
                  setState(() => _to = picked);
                },
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(onPressed: _loading ? null : _load, child: Text(_loading ? 'Loading' : 'Load report')),
          if (_message != null) Text(_message!),
          if (report != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text('Completed sessions ${report['completedSessions']}'),
            Text('Simulated revenue PKR ${((report['revenueMinor'] as num?) ?? 0) / 100}'),
            Text('Bookings ${bookings.entries.map((entry) => '${entry.key} ${entry.value}').join(' · ')}'),
            Text('Cancellations ${bookings['cancelled'] ?? 0} · no-shows ${bookings['expired'] ?? 0}'),
            Text('Average duration ${((report['averageDurationMinutes'] as num?) ?? 0).toStringAsFixed(1)} minutes'),
            Text('Bay utilization $occupied of $total occupied now'),
            Text('Sensor health ${health.entries.map((entry) => '${entry.key} ${entry.value}').join(' · ')}'),
            Text('Demonstration snapshots ${report['demonstrationSnapshots']} · other observations ${report['observedSnapshots']}'),
          ],
        ],
      ),
    );
  }
}
