import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_fields.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

class AdminFacilityDetailsScreen extends StatefulWidget {
  const AdminFacilityDetailsScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  State<AdminFacilityDetailsScreen> createState() =>
      _AdminFacilityDetailsScreenState();
}

class _AdminFacilityDetailsScreenState
    extends State<AdminFacilityDetailsScreen> {
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _timezone = TextEditingController();
  final _opens = TextEditingController();
  final _closes = TextEditingController();
  var _status = 'active';
  var _saving = false;
  var _loaded = false;
  String? _facilityName;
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
      if (!mounted) return;
      if (row == null) {
        setState(() => _message = 'Facility not found.');
        return;
      }
      _name.text = facilityText(row['name'], '');
      _address.text = '${row['address'] ?? ''}';
      _timezone.text = facilityText(row['timezone'], '');
      _opens.text = facilityTimeInput(row['opens_at']);
      _closes.text = facilityTimeInput(row['closes_at']);
      _status = '${row['status'] ?? 'active'}';
      setState(() {
        _facilityName = facilityText(row['name'], 'Facility details');
        _loaded = true;
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    }
  }

  Future<void> _save() async {
    final id = widget.facilityId;
    if (id == null || _name.text.trim().isEmpty) {
      setState(() => _message = 'Enter a facility name.');
      return;
    }
    final name = _name.text.trim();
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().saveFacility(
        id: id,
        name: name,
        address: _address.text.trim(),
        timezone: _timezone.text.trim(),
        opensAt: _opens.text.trim(),
        closesAt: _closes.text.trim(),
        status: _status,
      );
      if (mounted) {
        setState(() {
          _facilityName = name;
          _message = 'Facility saved.';
        });
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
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
    final feedback = AdminFacilityNotice(
      message: _message,
      tone: _message == 'Facility saved.'
          ? FacilityTone.positive
          : FacilityTone.error,
    );
    return AdminFacilityWorkspace(
      title: _facilityName ?? 'Facility details',
      eyebrow: 'Facilities / Facility details',
      description:
          'Update the facility profile, operating hours, or reservation availability.',
      icon: Icons.apartment_rounded,
      body: !_loaded
          ? (_message == null
                ? const AdminFacilityLoading('Loading facility…')
                : feedback)
          : Column(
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
                feedback,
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
