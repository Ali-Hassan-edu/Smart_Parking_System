import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  String? _message;
  String _query = '';
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _future = staffRows('profiles', orderBy: 'created_at');
  }

  Future<void> _save(
    Map<String, dynamic> row,
    String role,
    String status,
  ) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().setProfile(
        userId: '${row['id']}',
        role: role,
        status: status,
      );
      if (!mounted) return;
      setState(() {
        _message = 'Profile saved.';
        _future = staffRows('profiles', orderBy: 'created_at');
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _edit(Map<String, dynamic> row) async {
    var role = '${row['role']}';
    var status = '${row['status']}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${row['full_name']}'),
        scrollable: true,
        content: StatefulBuilder(
          builder: (context, setLocal) => Column(
            mainAxisSize: MainAxisSize.min,
            spacing: AppSpacing.sm,
            children: [
              Text('${row['email']}'),
              DropdownButtonFormField<String>(
                initialValue: role,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'driver', child: Text('Driver')),
                  DropdownMenuItem(value: 'operator', child: Text('Operator')),
                  DropdownMenuItem(
                    value: 'administrator',
                    child: Text('Administrator'),
                  ),
                ],
                onChanged: (value) => setLocal(() => role = value ?? role),
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Status'),
                items: const [
                  DropdownMenuItem(value: 'active', child: Text('Active')),
                  DropdownMenuItem(value: 'blocked', child: Text('Blocked')),
                ],
                onChanged: (value) => setLocal(() => status = value ?? status),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (mounted && confirmed == true) {
      await _save(row, role, status);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Administration',
      title: 'User accounts',
      icon: Icons.group_outlined,
      description:
          'Manage roles and account access. Public sign-up creates driver accounts only.',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminRecordState.loading(title: 'Loading accounts…');
          }
          if (snapshot.hasError) {
            return AdminRecordState.error(
              message: '${snapshot.error}',
              action: TextButton(
                onPressed: () {
                  final profiles = staffRows('profiles', orderBy: 'created_at');
                  setState(() {
                    _future = profiles;
                  });
                },
                child: const Text('Try again'),
              ),
            );
          }
          final rows = snapshot.data ?? [];
          final visible = rows
              .where(
                (row) => '${row['full_name']} ${row['email']} ${row['role']}'
                    .toLowerCase()
                    .contains(_query),
              )
              .toList();
          return AdminRecordSections(
            children: [
              AdminRecordPanel(
                child: TextFormField(
                  initialValue: _query,
                  decoration: const InputDecoration(
                    labelText: 'Search name, email or role',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (value) =>
                      setState(() => _query = value.trim().toLowerCase()),
                ),
              ),
              if (_saving)
                const LinearProgressIndicator(
                  semanticsLabel: 'Saving user profile',
                ),
              if (_message != null)
                Semantics(liveRegion: true, child: Text(_message!)),
              if (visible.isEmpty)
                AdminRecordState.empty(
                  title: rows.isEmpty
                      ? 'No accounts visible'
                      : 'No matching accounts',
                  message: rows.isEmpty
                      ? 'Profiles will appear when they are available to this account.'
                      : 'Try a different name, email, or role.',
                ),
              for (final row in visible)
                AdminRecordEntry(
                  key: ValueKey(row['id']),
                  icon: Icons.person_outline,
                  title: '${row['full_name']}',
                  description: '${row['email']}',
                  details: [
                    AdminRecordStatus(row['role']),
                    AdminRecordStatus(row['status']),
                  ],
                  onTap: _saving ? null : () => _edit(row),
                ),
            ],
          );
        },
      ),
    );
  }
}
