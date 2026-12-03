import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminZonesScreen extends StatefulWidget {
  const AdminZonesScreen({super.key});

  @override
  State<AdminZonesScreen> createState() => _AdminZonesScreenState();
}

class _AdminZonesScreenState extends State<AdminZonesScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  String? _facilityId;
  String? _floorId;
  String? _editingId;
  var _vehicleClass = 'car';
  var _saving = false;
  String? _message;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = Future.wait([
      staffRows('facilities', columns: 'id, name', orderBy: 'name'),
      staffRows('parking_floors', columns: 'id, facility_id, name', orderBy: 'name'),
      staffRows('parking_zones', columns: 'id, facility_id, floor_id, code, name, vehicle_class', orderBy: 'code'),
    ]);
  }

  Future<void> _save() async {
    if (_facilityId == null || _floorId == null || _code.text.trim().isEmpty || _name.text.trim().isEmpty) {
      setState(() => _message = 'Choose a facility and floor, then enter a code and name.');
      return;
    }
    setState(() => _saving = true);
    try {
      await const StaffOperations().saveZone(
        id: _editingId,
        facilityId: _facilityId!,
        floorId: _floorId!,
        code: _code.text.trim(),
        name: _name.text.trim(),
        vehicleClass: _vehicleClass,
      );
      _code.clear();
      _name.clear();
      _editingId = null;
      setState(() {
        _message = 'Zone saved.';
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
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Zones')),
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
          final floors = snapshot.data![1].where((floor) => floor['facility_id'] == _facilityId).toList();
          final zones = snapshot.data![2];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              DropdownButtonFormField<String>(
                initialValue: facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
                decoration: const InputDecoration(labelText: 'Facility'),
                items: [
                  for (final facility in facilities)
                    DropdownMenuItem(value: '${facility['id']}', child: Text('${facility['name']}')),
                ],
                onChanged: (value) => setState(() {
                  _facilityId = value;
                  _floorId = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: floors.any((item) => item['id'] == _floorId) ? _floorId : null,
                decoration: const InputDecoration(labelText: 'Floor'),
                items: [
                  for (final floor in floors)
                    DropdownMenuItem(value: '${floor['id']}', child: Text('${floor['name']}')),
                ],
                onChanged: (value) => setState(() => _floorId = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(controller: _code, decoration: const InputDecoration(labelText: 'Zone code')),
              const SizedBox(height: AppSpacing.sm),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Zone name')),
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
              if (_message != null) Text(_message!),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(label: _saving ? 'Saving' : 'Save zone', onPressed: _saving ? null : _save),
              const SizedBox(height: AppSpacing.lg),
              for (final zone in zones)
                ListTile(
                  title: Text('${zone['code']} · ${zone['name']}'),
                  subtitle: Text('${zone['vehicle_class']}'),
                  onTap: () {
                    _editingId = '${zone['id']}';
                    _facilityId = '${zone['facility_id']}';
                    _floorId = '${zone['floor_id']}';
                    _code.text = '${zone['code']}';
                    _name.text = '${zone['name']}';
                    _vehicleClass = '${zone['vehicle_class']}';
                    setState(() => _message = 'Editing ${zone['code']}');
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
