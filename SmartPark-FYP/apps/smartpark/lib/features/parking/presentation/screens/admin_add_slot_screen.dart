import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminAddSlotScreen extends StatefulWidget {
  const AdminAddSlotScreen({super.key});

  @override
  State<AdminAddSlotScreen> createState() => _AdminAddSlotScreenState();
}

class _AdminAddSlotScreenState extends State<AdminAddSlotScreen> {
  final _code = TextEditingController();
  final _width = TextEditingController(text: '250');
  final _length = TextEditingController(text: '500');
  final _device = TextEditingController();
  String? _facilityId;
  String? _floorId;
  String? _zoneId;
  var _type = 'car';
  var _availability = 'available';
  var _saving = false;
  String? _message;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _future = Future.wait([
      staffRows('facilities', columns: 'id, name', orderBy: 'name'),
      staffRows('parking_floors', columns: 'id, facility_id, name', orderBy: 'name'),
      staffRows('parking_zones', columns: 'id, facility_id, floor_id, code', orderBy: 'code'),
    ]);
  }

  Future<void> _save() async {
    final width = int.tryParse(_width.text.trim());
    final length = int.tryParse(_length.text.trim());
    if (_facilityId == null || _floorId == null || _zoneId == null || _code.text.trim().isEmpty || width == null || length == null) {
      setState(() => _message = 'Choose facility, floor, and zone, then enter a code and dimensions.');
      return;
    }
    setState(() => _saving = true);
    try {
      final slotId = await const StaffOperations().saveSlot(
        facilityId: _facilityId!,
        floorId: _floorId!,
        zoneId: _zoneId!,
        code: _code.text.trim(),
        slotType: _type,
        availability: _availability,
        widthCm: width,
        lengthCm: length,
        geometry: const {'x': 40, 'y': 40, 'width': 80, 'height': 48},
      );
      if (_device.text.trim().isNotEmpty) {
        await const StaffOperations().assignSensor(slotId: slotId, deviceId: _device.text.trim());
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Add parking bay')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final facilities = snapshot.data![0];
          final floors = snapshot.data![1].where((row) => row['facility_id'] == _facilityId).toList();
          final zones = snapshot.data![2].where((row) => row['floor_id'] == _floorId).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              DropdownButtonFormField<String>(
                initialValue: facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
                decoration: const InputDecoration(labelText: 'Facility'),
                items: [for (final item in facilities) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
                onChanged: (value) => setState(() {
                  _facilityId = value;
                  _floorId = null;
                  _zoneId = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: floors.any((item) => item['id'] == _floorId) ? _floorId : null,
                decoration: const InputDecoration(labelText: 'Floor'),
                items: [for (final item in floors) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
                onChanged: (value) => setState(() {
                  _floorId = value;
                  _zoneId = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: zones.any((item) => item['id'] == _zoneId) ? _zoneId : null,
                decoration: const InputDecoration(labelText: 'Zone'),
                items: [for (final item in zones) DropdownMenuItem(value: '${item['id']}', child: Text('${item['code']}'))],
                onChanged: (value) => setState(() => _zoneId = value),
              ),
              const SizedBox(height: AppSpacing.sm),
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
          );
        },
      ),
    );
  }
}
