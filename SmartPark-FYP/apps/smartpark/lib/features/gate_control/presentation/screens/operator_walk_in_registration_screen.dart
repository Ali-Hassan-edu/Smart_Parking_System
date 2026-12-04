import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorWalkInRegistrationScreen extends StatefulWidget {
  const OperatorWalkInRegistrationScreen({super.key});

  @override
  State<OperatorWalkInRegistrationScreen> createState() => _OperatorWalkInRegistrationScreenState();
}

class _OperatorWalkInRegistrationScreenState extends State<OperatorWalkInRegistrationScreen> {
  final _plate = TextEditingController();
  String? _facilityId;
  String? _slotId;
  var _type = 'car';
  var _saving = false;
  String? _message;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _future = Future.wait([
      staffRows('facilities', columns: 'id, name, status', orderBy: 'name'),
      staffRows('parking_slots', columns: 'id, facility_id, code, slot_type, operational_availability, physical_occupancy', limit: 200),
    ]);
  }

  Future<void> _save() async {
    if (_slotId == null || _plate.text.trim().isEmpty) {
      setState(() => _message = 'Choose a free bay and enter the plate.');
      return;
    }
    setState(() => _saving = true);
    try {
      final result = await const StaffOperations().manualEntry(
        slotId: _slotId!,
        plate: _plate.text.trim(),
        vehicleType: _type,
      );
      if (!mounted) {
        return;
      }
      setState(() => _message = '${result['plate']} is entering ${result['referenceCode']}.');
      context.go(RoutePaths.operatorDashboard);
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
    _plate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Walk-in registration')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final facilities = snapshot.data![0].where((row) => row['status'] != 'disabled').toList();
          final slots = snapshot.data![1].where((row) {
            final typeMatches = _type == 'motorcycle'
                ? row['slot_type'] == 'motorcycle'
                : row['slot_type'] == 'car' || row['slot_type'] == 'ev';
            return row['facility_id'] == _facilityId &&
                typeMatches &&
                row['operational_availability'] == 'available' &&
                row['physical_occupancy'] != 'occupied';
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('An unknown plate is admitted here. A plate that already belongs to a driver uses that driver. The vehicle then drives to the bay.'),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Facility'),
                items: [
                  for (final item in facilities)
                    DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}', overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (value) => setState(() {
                  _facilityId = value;
                  _slotId = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _type == 'car'
                        ? FilledButton(onPressed: () {}, child: const Text('Car'))
                        : OutlinedButton(
                            onPressed: () => setState(() {
                              _type = 'car';
                              _slotId = null;
                            }),
                            child: const Text('Car'),
                          ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _type == 'motorcycle'
                        ? FilledButton(onPressed: () {}, child: const Text('Bike'))
                        : OutlinedButton(
                            onPressed: () => setState(() {
                              _type = 'motorcycle';
                              _slotId = null;
                            }),
                            child: const Text('Bike'),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                key: ValueKey('$_facilityId-$_type'),
                initialValue: slots.any((item) => item['id'] == _slotId) ? _slotId : null,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Available bay'),
                items: [
                  for (final item in slots)
                    DropdownMenuItem(value: '${item['id']}', child: Text('${item['code']}', overflow: TextOverflow.ellipsis)),
                ],
                onChanged: (value) => setState(() => _slotId = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: _plate,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Plate'),
              ),
              if (_message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(_message!),
              ],
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: _saving ? 'Saving' : 'Admit vehicle', onPressed: _saving ? null : _save),
            ],
          );
        },
      ),
    );
  }
}