import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/shared/widgets/forms/staff_editor.dart';

class AdminAddFacilityScreen extends StatefulWidget {
  const AdminAddFacilityScreen({super.key});

  @override
  State<AdminAddFacilityScreen> createState() => _AdminAddFacilityScreenState();
}

class _AdminAddFacilityScreenState extends State<AdminAddFacilityScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _timezone = TextEditingController(text: 'Asia/Karachi');
  final _opens = TextEditingController(text: '08:00');
  final _closes = TextEditingController(text: '22:00');
  var _status = 'active';
  var _saving = false;
  String? _message;

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _timezone.dispose();
    _opens.dispose();
    _closes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().isEmpty) {
      setState(() => _message = 'Enter a facility name.');
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().saveFacility(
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
  Widget build(BuildContext context) {
    return StaffEditor(
      title: 'Add facility',
      saving: _saving,
      message: _message,
      onSave: _save,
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
