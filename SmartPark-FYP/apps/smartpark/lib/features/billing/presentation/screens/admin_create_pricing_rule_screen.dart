import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/forms/staff_editor.dart';

class AdminCreatePricingRuleScreen extends StatefulWidget {
  const AdminCreatePricingRuleScreen({super.key});

  @override
  State<AdminCreatePricingRuleScreen> createState() => _AdminCreatePricingRuleScreenState();
}

class _AdminCreatePricingRuleScreenState extends State<AdminCreatePricingRuleScreen> {
  final _first = TextEditingController(text: '200');
  final _next = TextEditingController(text: '100');
  final _minimum = TextEditingController(text: '0');
  final _multiplier = TextEditingController(text: '12500');
  final _peakStart = TextEditingController(text: '17:00');
  final _peakEnd = TextEditingController(text: '20:00');
  String? _facilityId;
  var _vehicleClass = 'car';
  var _enabled = true;
  var _saving = false;
  String? _message;
  List<Map<String, dynamic>> _facilities = [];

  @override
  void initState() {
    super.initState();
    staffRows('facilities', columns: 'id, name', orderBy: 'name').then((rows) {
      if (mounted) {
        setState(() => _facilities = rows);
      }
    });
  }

  Future<void> _save() async {
    final first = int.tryParse(_first.text.trim());
    final next = int.tryParse(_next.text.trim());
    final minimum = int.tryParse(_minimum.text.trim());
    final multiplier = int.tryParse(_multiplier.text.trim());
    if (_facilityId == null || first == null || next == null || minimum == null || multiplier == null) {
      setState(() => _message = 'Enter whole rupee amounts and a multiplier of at least 10000 basis points.');
      return;
    }
    setState(() => _saving = true);
    try {
      await const StaffOperations().savePricingRule(
        facilityId: _facilityId!,
        vehicleClass: _vehicleClass,
        firstHourMinor: first * 100,
        nextHourMinor: next * 100,
        minimumFeeMinor: minimum * 100,
        peakStart: _peakStart.text.trim().isEmpty ? null : _peakStart.text.trim(),
        peakEnd: _peakEnd.text.trim().isEmpty ? null : _peakEnd.text.trim(),
        peakMultiplierBps: multiplier,
        effectiveFrom: DateTime.now(),
        enabled: _enabled,
      );
      setState(() => _message = 'Pricing rule saved. Active checkout quotes stay frozen.');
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
    _first.dispose();
    _next.dispose();
    _minimum.dispose();
    _multiplier.dispose();
    _peakStart.dispose();
    _peakEnd.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StaffEditor(
      title: 'Create pricing rule',
      saving: _saving,
      message: _message,
      onSave: _save,
      children: [
        DropdownButtonFormField<String>(
          initialValue: _facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
          decoration: const InputDecoration(labelText: 'Facility'),
          items: [for (final item in _facilities) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
          onChanged: (value) => setState(() => _facilityId = value),
        ),
        const SizedBox(height: AppSpacing.sm),
        DropdownButtonFormField<String>(
          initialValue: _vehicleClass,
          decoration: const InputDecoration(labelText: 'Vehicle class'),
          items: const [
            DropdownMenuItem(value: 'car', child: Text('Car')),
            DropdownMenuItem(value: 'motorcycle', child: Text('Motorcycle')),
            DropdownMenuItem(value: 'ev', child: Text('EV')),
          ],
          onChanged: (value) => setState(() => _vehicleClass = value ?? 'car'),
        ),
        TextField(controller: _first, decoration: const InputDecoration(labelText: 'First hour PKR'), keyboardType: TextInputType.number),
        TextField(controller: _next, decoration: const InputDecoration(labelText: 'Next hour PKR'), keyboardType: TextInputType.number),
        TextField(controller: _minimum, decoration: const InputDecoration(labelText: 'Minimum fee PKR'), keyboardType: TextInputType.number),
        TextField(controller: _peakStart, decoration: const InputDecoration(labelText: 'Peak start HH:MM')),
        TextField(controller: _peakEnd, decoration: const InputDecoration(labelText: 'Peak end HH:MM')),
        TextField(controller: _multiplier, decoration: const InputDecoration(labelText: 'Peak multiplier basis points')),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Enabled'),
          value: _enabled,
          onChanged: (value) => setState(() => _enabled = value),
        ),
      ],
    );
  }
}
