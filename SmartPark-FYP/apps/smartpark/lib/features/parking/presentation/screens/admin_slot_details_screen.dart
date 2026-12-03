import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminSlotDetailsScreen extends StatefulWidget {
  const AdminSlotDetailsScreen({this.slotId, super.key});

  final String? slotId;

  @override
  State<AdminSlotDetailsScreen> createState() => _AdminSlotDetailsScreenState();
}

class _AdminSlotDetailsScreenState extends State<AdminSlotDetailsScreen> {
  Map<String, dynamic>? _slot;
  final _code = TextEditingController();
  final _width = TextEditingController();
  final _length = TextEditingController();
  final _device = TextEditingController();
  var _type = 'car';
  var _availability = 'available';
  var _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final id = widget.slotId;
    if (id == null) {
      setState(() => _message = 'No bay was selected.');
      return;
    }
    try {
      final slot = await staffOne('parking_slots', id);
      final sensors = await staffRows('virtual_sensors', equals: {'slot_id': id}, limit: 1);
      if (!mounted) {
        return;
      }
      if (slot == null) {
        setState(() => _message = 'Bay not found.');
        return;
      }
      _code.text = '${slot['code']}';
      _width.text = '${slot['width_cm']}';
      _length.text = '${slot['length_cm']}';
      _type = '${slot['slot_type']}';
      _availability = '${slot['operational_availability']}';
      if (sensors.isNotEmpty) {
        _device.text = '${sensors.first['device_id']}';
      }
      setState(() => _slot = slot);
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  Future<void> _save() async {
    final slot = _slot;
    final width = int.tryParse(_width.text.trim());
    final length = int.tryParse(_length.text.trim());
    if (slot == null || width == null || length == null || _code.text.trim().isEmpty) {
      setState(() => _message = 'Enter a code and positive dimensions.');
      return;
    }
    setState(() => _saving = true);
    try {
      await const StaffOperations().saveSlot(
        id: '${slot['id']}',
        facilityId: '${slot['facility_id']}',
        floorId: '${slot['floor_id']}',
        zoneId: '${slot['zone_id']}',
        code: _code.text.trim(),
        slotType: _type,
        availability: _availability,
        widthCm: width,
        lengthCm: length,
        geometry: slot['geometry'] is Map
            ? Map<String, dynamic>.from(slot['geometry'] as Map)
            : const {'x': 40, 'y': 40, 'width': 80, 'height': 48},
      );
      if (_device.text.trim().isNotEmpty) {
        await const StaffOperations().assignSensor(slotId: '${slot['id']}', deviceId: _device.text.trim());
      }
      setState(() => _message = 'Bay saved.');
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
    _code.dispose();
    _width.dispose();
    _length.dispose();
    _device.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_slot == null && _message == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Bay details')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('An active reservation or session blocks changes to the code, type, zone, and availability. Dimensions and the sensor can still be reviewed.'),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _code, decoration: const InputDecoration(labelText: 'Bay code')),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Bay type'),
            items: const [
              DropdownMenuItem(value: 'car', child: Text('Car')),
              DropdownMenuItem(value: 'motorcycle', child: Text('Motorcycle')),
              DropdownMenuItem(value: 'ev', child: Text('EV')),
            ],
            onChanged: (value) => setState(() => _type = value ?? 'car'),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<String>(
            initialValue: _availability,
            decoration: const InputDecoration(labelText: 'Operational availability'),
            items: const [
              DropdownMenuItem(value: 'available', child: Text('Available')),
              DropdownMenuItem(value: 'out_of_service', child: Text('Out of service')),
            ],
            onChanged: (value) => setState(() => _availability = value ?? 'available'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(controller: _width, decoration: const InputDecoration(labelText: 'Width cm'), keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.sm),
          TextField(controller: _length, decoration: const InputDecoration(labelText: 'Length cm'), keyboardType: TextInputType.number),
          const SizedBox(height: AppSpacing.sm),
          TextField(controller: _device, decoration: const InputDecoration(labelText: 'Virtual sensor device id')),
          if (_message != null) Text(_message!),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: _saving ? 'Saving' : 'Save bay', onPressed: _saving ? null : _save),
        ],
      ),
    );
  }
}
