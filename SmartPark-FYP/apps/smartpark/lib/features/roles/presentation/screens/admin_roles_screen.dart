import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminRolesScreen extends StatefulWidget {
  const AdminRolesScreen({super.key});

  @override
  State<AdminRolesScreen> createState() => _AdminRolesScreenState();
}

class _AdminRolesScreenState extends State<AdminRolesScreen> {
  late Future<List<List<Map<String, dynamic>>>> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = Future.wait([
      staffRows('profiles', columns: 'id, full_name, email, role', orderBy: 'created_at'),
      staffRows('facilities', columns: 'id, name', orderBy: 'name'),
      staffRows('user_facility_access', columns: 'user_id, facility_id', limit: 200),
    ]);
  }

  Future<void> _toggle(String userId, String facilityId, bool grant) async {
    try {
      await const StaffOperations().assignOperator(
        userId: userId,
        facilityId: facilityId,
        grant: grant,
      );
      setState(() {
        _message = grant ? 'Facility assigned.' : 'Facility removed.';
        _reload();
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Operator facilities')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final operators = snapshot.data![0].where((row) => row['role'] == 'operator').toList();
          final facilities = snapshot.data![1];
          final access = snapshot.data![2];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('An operator can authorize gates and see records only for assigned facilities.'),
              if (_message != null) Text(_message!),
              if (operators.isEmpty) const Text('No operator profiles yet. Set a role from Users first.'),
              for (final operator in operators) ...[
                Text('${operator['full_name']} · ${operator['email']}', style: const TextStyle(fontWeight: FontWeight.w700)),
                for (final facility in facilities)
                  SwitchListTile(
                    title: Text('${facility['name']}'),
                    value: access.any(
                      (row) => row['user_id'] == operator['id'] && row['facility_id'] == facility['id'],
                    ),
                    onChanged: (value) => _toggle('${operator['id']}', '${facility['id']}', value),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}
