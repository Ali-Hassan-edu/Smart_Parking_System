import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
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
  var _saving = false;
  String? _message;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _future = Future.wait([
      staffRows('facilities', columns: 'id, name, status', orderBy: 'name'),
      staffRows('parking_slots', columns: 'id, facility_id, code, operational_availability, physical_occupancy', limit: 200),
    ]);
  }

  Future<void> _save() async {
    if (_slotId == null || _plate.text.trim().isEmpty) {
      setState(() => _message = 'Choose an available bay and enter a registered plate.');
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final result = await const StaffOperations().registerWalkIn(
        slotId: _slotId!,
        plate: _plate.text.trim(),
        arrival: now,
        departure: now.add(const Duration(hours: 1)),
      );
      final token = '${result['ticketToken'] ?? ''}';
      try {
        final entry = await const ParkingLifecycleApi().authorizeEntry(token);
        if (!mounted) {
          return;
        }
        setState(() => _message = 'Walk-in ${result['referenceCode']} entered. Session ${entry['sessionId']}. Ticket $token');
      } on ApiException catch (error) {
        if (!mounted) {
          return;
        }
        setState(() => _message = 'Reservation ${result['referenceCode']} was saved, but entry was not authorized: ${error.message}. Ticket $token');
      }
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
            return row['facility_id'] == _facilityId &&
                row['operational_availability'] == 'available' &&
                row['physical_occupancy'] != 'occupied';
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('The plate must already belong to one driver. The reservation uses the normal bay, price, and overlap rules.'),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
                decoration: const InputDecoration(labelText: 'Facility'),
                items: [for (final item in facilities) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
                onChanged: (value) => setState(() {
                  _facilityId = value;
                  _slotId = null;
                }),
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: slots.any((item) => item['id'] == _slotId) ? _slotId : null,
                decoration: const InputDecoration(labelText: 'Available bay'),
                items: [for (final item in slots) DropdownMenuItem(value: '${item['id']}', child: Text('${item['code']}'))],
                onChanged: (value) => setState(() => _slotId = value),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(controller: _plate, decoration: const InputDecoration(labelText: 'Registered plate')),
              if (_message != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(_message!),
              ],
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: _saving ? 'Saving' : 'Register walk-in', onPressed: _saving ? null : _save),
            ],
          );
        },
      ),
    );
  }
}