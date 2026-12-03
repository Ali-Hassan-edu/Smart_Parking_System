import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  late Future<List<Map<String, dynamic>>> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = staffRows('profiles', orderBy: 'created_at');
  }

  Future<void> _save(Map<String, dynamic> row, String role, String status) async {
    try {
      await const StaffOperations().setProfile(userId: '${row['id']}', role: role, status: status);
      setState(() {
        _message = 'Profile saved.';
        _future = staffRows('profiles', orderBy: 'created_at');
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  Future<void> _edit(Map<String, dynamic> row) async {
    var role = '${row['role']}';
    var status = '${row['status']}';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${row['full_name']}'),
        content: StatefulBuilder(
          builder: (context, setLocal) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('${row['email']}'),
              DropdownButtonFormField<String>(
                initialValue: role,
                decoration: const InputDecoration(labelText: 'Role'),
                items: const [
                  DropdownMenuItem(value: 'driver', child: Text('Driver')),
                  DropdownMenuItem(value: 'operator', child: Text('Operator')),
                  DropdownMenuItem(value: 'administrator', child: Text('Administrator')),
                ],
                onChanged: (value) => setLocal(() => role = value ?? role),
              ),
              DropdownButtonFormField<String>(
                initialValue: status,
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
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Close')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Save')),
        ],
      ),
    );
    if (confirmed == true) {
      await _save(row, role, status);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Users')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final rows = snapshot.data ?? [];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Roles are stored on the profile. Public signup still creates drivers only.'),
              if (_message != null) Text(_message!),
              for (final row in rows)
                ListTile(
                  title: Text('${row['full_name']} · ${row['email']}'),
                  subtitle: Text('${row['role']} · ${row['status']}'),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => _edit(row),
                ),
            ],
          );
        },
      ),
    );
  }
}
