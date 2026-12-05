import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/common/menu_tiles.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';
import 'package:smartpark/shared/widgets/forms/change_password_sheet.dart';
import 'package:smartpark/shared/widgets/navigation/staff_sidebar.dart';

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
  String? _facilityError;
  bool _loadingFacilities = true;
  bool _loadingSettings = false;
  bool _settingsReady = false;
  bool _saving = false;
  int _settingsRequest = 0;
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

  Future<void> _loadSettings(String facilityId) async {
    final request = ++_settingsRequest;
    setState(() {
      _loadingSettings = true;
      _settingsReady = false;
      _message = null;
    });
    try {
      final rows = await staffRows(
        'simulator_settings',
        equals: {'facility_id': facilityId},
        limit: 1,
      );
      if (!mounted || request != _settingsRequest) return;
      _heartbeat.text = '${rows.firstOrNull?['demo_heartbeat_seconds'] ?? 30}';
      _stuck.text = '${rows.firstOrNull?['stuck_threshold_hours'] ?? 12}';
      setState(() => _settingsReady = true);
    } on ApiException catch (error) {
      if (mounted && request == _settingsRequest) {
        setState(() => _message = error.message);
      }
    } finally {
      if (mounted && request == _settingsRequest) {
        setState(() => _loadingSettings = false);
      }
    }
  }

  Future<void> _save() async {
    if (_saving || !_settingsReady) return;
    final heartbeat = int.tryParse(_heartbeat.text.trim());
    final stuck = int.tryParse(_stuck.text.trim());
    if (_facilityId == null || heartbeat == null || stuck == null) {
      setState(
        () => _message =
            'Choose a facility and enter the heartbeat and stuck thresholds.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().saveSimulatorSettings(
        facilityId: _facilityId!,
        heartbeatSeconds: heartbeat,
        stuckHours: stuck,
      );
      if (mounted) setState(() => _message = 'Sensor timing saved.');
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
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
    return AdminRecordsWorkspace(
      section: 'Administration',
      title: 'Console settings',
      icon: Icons.settings_outlined,
      description:
          'Manage sensor timing by facility and review the rules enforced by the parking system.',
      child: AdminRecordSections(
        children: [
          const _AccountPanel(),
          AdminRecordPanel(
            title: 'Sensor timing',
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
                    message: _facilityError,
                    action: TextButton(
                      onPressed: () {
                        setState(() => _loadingFacilities = true);
                        _loadFacilities();
                      },
                      child: const Text('Try again'),
                    ),
                  )
                else if (_facilities.isEmpty)
                  const Text('There are no facilities to configure.')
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
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() => _facilityId = value);
                            if (value != null) {
                              _loadSettings(value);
                            }
                          },
                  ),
                if (_loadingSettings || _saving)
                  LinearProgressIndicator(
                    semanticsLabel: _saving
                        ? 'Saving sensor timing'
                        : 'Loading sensor timing',
                  ),
                if (_settingsReady) ...[
                  AdminRecordFields(
                    children: [
                      TextField(
                        enabled: !_saving,
                        controller: _heartbeat,
                        decoration: const InputDecoration(
                          labelText: 'Heartbeat seconds',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      TextField(
                        enabled: !_saving,
                        controller: _stuck,
                        decoration: const InputDecoration(
                          labelText: 'Stuck occupancy hours',
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ],
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Save sensor timing'),
                    ),
                  ),
                ] else if (!_loadingSettings && _facilityId != null)
                  TextButton(
                    onPressed: () => _loadSettings(_facilityId!),
                    child: const Text('Retry loading sensor timing'),
                  ),
                if (_message != null)
                  Semantics(liveRegion: true, child: Text(_message!)),
              ],
            ),
          ),
          const AdminRecordPanel(
            title: 'Parking rules',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xs,
              children: [
                Text('Arrival hold: 15 minutes after the scheduled arrival.'),
                Text(
                  'Checkout quotes: valid for 10 minutes. The paid amount is the receipt total.',
                ),
                Text(
                  'Occupancy: changes only after three matching sensor readings.',
                ),
              ],
            ),
          ),
          AdminRecordPanel(
            title: 'Related settings',
            child: Column(
              children: [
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
          ),
        ],
      ),
    );
  }
}

class _AccountPanel extends ConsumerStatefulWidget {
  const _AccountPanel();

  @override
  ConsumerState<_AccountPanel> createState() => _AccountPanelState();
}

class _AccountPanelState extends ConsumerState<_AccountPanel> {
  var _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut || !await confirmStaffSignOut(context) || !mounted) return;
    setState(() => _signingOut = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authSessionControllerProvider.notifier).logout();
      router.go(RoutePaths.adminLogin);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not sign out. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionControllerProvider).session;
    return AdminRecordPanel(
      title: 'Your account',
      description: session?.email,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
        children: [
          MenuTile(
            icon: Icons.account_circle_outlined,
            label: 'Profile',
            subtitle: 'Account details and permissions',
            color: AppColors.primary,
            onTap: () => context.go(RoutePaths.adminProfile),
          ),
          MenuTile(
            icon: Icons.lock_outline,
            label: 'Change password',
            subtitle: 'Set a new password for staff sign-in',
            color: AppColors.accent,
            onTap: () => showChangePasswordSheet(context),
          ),
          MenuTile(
            icon: Icons.logout_rounded,
            label: _signingOut ? 'Signing out…' : 'Sign out',
            subtitle: 'Return to the staff sign-in page',
            destructive: true,
            onTap: _signingOut ? null : _signOut,
          ),
        ],
      ),
    );
  }
}
