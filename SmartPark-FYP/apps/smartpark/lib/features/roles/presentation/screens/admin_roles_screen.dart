import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminRolesScreen extends StatefulWidget {
  const AdminRolesScreen({super.key});

  @override
  State<AdminRolesScreen> createState() => _AdminRolesScreenState();
}

class _AdminRolesScreenState extends State<AdminRolesScreen> {
  late Future<List<List<Map<String, dynamic>>>> _future;
  String? _message;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = Future.wait([
      staffRows(
        'profiles',
        columns: 'id, full_name, email, role',
        orderBy: 'created_at',
      ),
      staffRows('facilities', columns: 'id, name', orderBy: 'name'),
      staffRows(
        'user_facility_access',
        columns: 'user_id, facility_id',
        limit: 200,
      ),
    ]);
  }

  Future<void> _toggle(String userId, String facilityId, bool grant) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().assignOperator(
        userId: userId,
        facilityId: facilityId,
        grant: grant,
      );
      if (!mounted) return;
      setState(() {
        _message = grant ? 'Facility assigned.' : 'Facility removed.';
        _reload();
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Administration',
      title: 'Operator facility access',
      icon: Icons.admin_panel_settings_outlined,
      description:
          'Operators can authorize gates and view records only for the facilities assigned here.',
      child: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return AdminRecordState.error(
              message: '${snapshot.error}',
              action: TextButton(
                onPressed: () => setState(_reload),
                child: const Text('Try again'),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const AdminRecordState.loading(
              title: 'Loading facility access…',
            );
          }
          final operators = snapshot.data![0]
              .where((row) => row['role'] == 'operator')
              .toList();
          final facilities = snapshot.data![1];
          final access = snapshot.data![2];
          return AdminRecordSections(
            children: [
              if (_saving)
                const LinearProgressIndicator(
                  semanticsLabel: 'Saving facility access',
                ),
              if (_message != null)
                Semantics(liveRegion: true, child: Text(_message!)),
              if (operators.isEmpty || facilities.isEmpty)
                AdminRecordState.empty(
                  title: operators.isEmpty
                      ? 'No operator profiles'
                      : 'No facilities',
                  message: operators.isEmpty
                      ? 'Assign an operator role from Users first.'
                      : 'Add a facility before assigning access.',
                )
              else
                for (final operator in operators)
                  AdminRecordPanel(
                    key: ValueKey(operator['id']),
                    title: '${operator['full_name']}',
                    description: '${operator['email']}',
                    child: Column(
                      children: [
                        for (final facility in facilities)
                          SwitchListTile(
                            title: Text('${facility['name']}'),
                            value: access.any(
                              (row) =>
                                  row['user_id'] == operator['id'] &&
                                  row['facility_id'] == facility['id'],
                            ),
                            onChanged:
                                _saving ||
                                    snapshot.connectionState !=
                                        ConnectionState.done
                                ? null
                                : (value) => _toggle(
                                    '${operator['id']}',
                                    '${facility['id']}',
                                    value,
                                  ),
                          ),
                      ],
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
