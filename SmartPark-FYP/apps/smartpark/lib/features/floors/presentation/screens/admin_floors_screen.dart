import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminFloorsScreen extends StatefulWidget {
  const AdminFloorsScreen({super.key});

  @override
  State<AdminFloorsScreen> createState() => _AdminFloorsScreenState();
}

class _AdminFloorsScreenState extends State<AdminFloorsScreen> {
  final _name = TextEditingController();
  final _level = TextEditingController(text: '0');
  String? _facilityId;
  String? _editingId;
  String? _message;
  var _saving = false;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = Future.wait([
      staffRows('facilities', columns: 'id, name', orderBy: 'name'),
      staffRows('parking_floors', columns: 'id, facility_id, name, level_index', orderBy: 'level_index'),
    ]);
  }

  Future<void> _save() async {
    final level = int.tryParse(_level.text.trim());
    if (_facilityId == null || _name.text.trim().isEmpty || level == null) {
      setState(() => _message = 'Choose a facility, name, and level.');
      return;
    }
    setState(() => _saving = true);
    try {
      await const StaffOperations().saveFloor(
        id: _editingId,
        facilityId: _facilityId!,
        name: _name.text.trim(),
        levelIndex: level,
      );
      _name.clear();
      _editingId = null;
      setState(() {
        _message = 'Floor saved.';
        _reload();
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Floors')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final facilities = snapshot.data![0];
          final floors = snapshot.data![1];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Floor name')),
              const SizedBox(height: AppSpacing.sm),
              TextField(controller: _level, decoration: const InputDecoration(labelText: 'Level index'), keyboardType: TextInputType.number),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
                decoration: const InputDecoration(labelText: 'Facility'),
                items: [
                  for (final facility in facilities)
                    DropdownMenuItem(value: '${facility['id']}', child: Text('${facility['name']}')),
                ],
                onChanged: (value) => setState(() => _facilityId = value),
              ),
              if (_message != null) Text(_message!),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(label: _saving ? 'Saving' : 'Save floor', onPressed: _saving ? null : _save),
              const SizedBox(height: AppSpacing.lg),
              for (final floor in floors)
                ListTile(
                  title: Text('${floor['name']} · level ${floor['level_index']}'),
                  subtitle: Text('${floor['facility_id']}'),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () {
                    _editingId = '${floor['id']}';
                    _facilityId = '${floor['facility_id']}';
                    _name.text = '${floor['name']}';
                    _level.text = '${floor['level_index']}';
                    setState(() => _message = 'Editing ${floor['name']}');
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
