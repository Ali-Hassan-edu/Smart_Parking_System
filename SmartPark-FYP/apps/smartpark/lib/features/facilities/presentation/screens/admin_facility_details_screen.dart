import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/forms/staff_editor.dart';

class AdminFacilityDetailsScreen extends StatefulWidget {
  const AdminFacilityDetailsScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  State<AdminFacilityDetailsScreen> createState() => _AdminFacilityDetailsScreenState();
}

class _AdminFacilityDetailsScreenState extends State<AdminFacilityDetailsScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _timezone = TextEditingController();
  final _opens = TextEditingController();
  final _closes = TextEditingController();
  var _status = 'active';
  var _saving = false;
  var _loaded = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.facilityId;
    if (id == null) {
      setState(() => _message = 'No facility was selected.');
      return;
    }
    try {
      final row = await staffOne('facilities', id);
      if (!mounted || row == null) {
        setState(() => _message = 'Facility not found.');
        return;
      }
      _name.text = '${row['name']}';
      _address.text = '${row['address'] ?? ''}';
      _timezone.text = '${row['timezone']}';
      _opens.text = '${row['opens_at']}'.substring(0, 5);
      _closes.text = '${row['closes_at']}'.substring(0, 5);
      _status = '${row['status'] ?? 'active'}';
      setState(() => _loaded = true);
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  Future<void> _save() async {
    final id = widget.facilityId;
    if (id == null || _name.text.trim().isEmpty) {
      setState(() => _message = 'Enter a facility name.');
      return;
    }
    setState(() => _saving = true);
    try {
      await const StaffOperations().saveFacility(
        id: id,
        name: _name.text.trim(),
        address: _address.text.trim(),
        timezone: _timezone.text.trim(),
        opensAt: _opens.text.trim(),
        closesAt: _closes.text.trim(),
        status: _status,
      );
      setState(() => _message = 'Facility saved.');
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
    _address.dispose();
    _timezone.dispose();
    _opens.dispose();
    _closes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded && _message == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return StaffEditor(
      title: 'Facility details',
      saving: _saving,
      message: _message,
      onSave: _loaded ? _save : null,
      children: [
        TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
        TextField(controller: _address, decoration: const InputDecoration(labelText: 'Address')),
        TextField(controller: _timezone, decoration: const InputDecoration(labelText: 'Timezone')),
        TextField(controller: _opens, decoration: const InputDecoration(labelText: 'Opens (HH:MM)')),
        TextField(controller: _closes, decoration: const InputDecoration(labelText: 'Closes (HH:MM)')),
        DropdownButtonFormField<String>(
          initialValue: _status,
          decoration: const InputDecoration(labelText: 'Status'),
          items: const [
            DropdownMenuItem(value: 'active', child: Text('Active')),
            DropdownMenuItem(value: 'disabled', child: Text('Disabled')),
          ],
          onChanged: (value) => setState(() => _status = value ?? 'active'),
        ),
      ],
    );
  }
}
