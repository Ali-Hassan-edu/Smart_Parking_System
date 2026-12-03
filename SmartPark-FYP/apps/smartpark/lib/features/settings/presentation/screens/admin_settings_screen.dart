import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});

  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _heartbeat = TextEditingController(text: '30');
  final _stuck = TextEditingController(text: '12');
  String? _facilityId;
  String? _message;
  List<Map<String, dynamic>> _facilities = [];

  @override
  void initState() {
    super.initState();
    staffRows('facilities', columns: 'id, name', orderBy: 'name').then((rows) {
      if (mounted) {
        setState(() => _facilities = rows);
      }
    });
  }

  Future<void> _loadSettings(String facilityId) async {
    final rows = await staffRows('simulator_settings', equals: {'facility_id': facilityId}, limit: 1);
    if (!mounted || rows.isEmpty) {
      return;
    }
    _heartbeat.text = '${rows.first['demo_heartbeat_seconds']}';
    _stuck.text = '${rows.first['stuck_threshold_hours']}';
    setState(() {});
  }

  Future<void> _save() async {
    final heartbeat = int.tryParse(_heartbeat.text.trim());
    final stuck = int.tryParse(_stuck.text.trim());
    if (_facilityId == null || heartbeat == null || stuck == null) {
      setState(() => _message = 'Choose a facility and enter the heartbeat and stuck thresholds.');
      return;
    }
    try {
      await const StaffOperations().saveSimulatorSettings(
        facilityId: _facilityId!,
        heartbeatSeconds: heartbeat,
        stuckHours: stuck,
      );
      setState(() => _message = 'Sensor timing saved. The 15-minute hold and 10-minute checkout stay in the database functions.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  void dispose() {
    _heartbeat.dispose();
    _stuck.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('Arrival hold is 15 minutes after the scheduled arrival.'),
          const SizedBox(height: AppSpacing.sm),
          const Text('Checkout quotes stay valid for 10 minutes. The paid amount is the receipt total.'),
          const SizedBox(height: AppSpacing.sm),
          const Text('Occupancy changes only after three matching sensor readings.'),
          const SizedBox(height: AppSpacing.lg),
          DropdownButtonFormField<String>(
            initialValue: _facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
            decoration: const InputDecoration(labelText: 'Facility'),
            items: [for (final item in _facilities) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
            onChanged: (value) {
              setState(() => _facilityId = value);
              if (value != null) {
                _loadSettings(value);
              }
            },
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(controller: _heartbeat, decoration: const InputDecoration(labelText: 'Heartbeat seconds'), keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.sm),
          TextField(controller: _stuck, decoration: const InputDecoration(labelText: 'Stuck occupancy hours'), keyboardType: TextInputType.number),
          if (_message != null) Text(_message!),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(label: 'Save sensor timing', onPressed: _save),
          const SizedBox(height: AppSpacing.lg),
          ListTile(
            title: const Text('Audit logs'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(RoutePaths.adminAuditLogs),
          ),
          ListTile(
            title: const Text('Pricing rules'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(RoutePaths.adminPricingRules),
          ),
          ListTile(
            title: const Text('Reports'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go(RoutePaths.adminReports),
          ),
        ],
      ),
    );
  }
}
