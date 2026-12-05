import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_fields.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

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
      if (mounted) setState(() => _message = 'Facility saved.');
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminFacilityWorkspace(
      title: 'Add facility',
      eyebrow: 'Facilities / New facility',
      description:
          'Set the facility’s address, local hours, and whether it can accept reservations.',
      icon: Icons.add_business_outlined,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AdminFacilityFields(
            name: _name,
            address: _address,
            timezone: _timezone,
            opens: _opens,
            closes: _closes,
            status: _status,
            onStatusChanged: (value) =>
                setState(() => _status = value ?? 'active'),
          ),
          const SizedBox(height: 16),
          AdminFacilityNotice(
            message: _message,
            tone: _message == 'Facility saved.'
                ? FacilityTone.positive
                : FacilityTone.error,
          ),
          AdminFacilitySubmit(
            label: 'Save facility',
            onPressed: _save,
            saving: _saving,
          ),
        ],
      ),
    );
  }
}
