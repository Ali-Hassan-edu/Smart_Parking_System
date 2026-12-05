import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';
import 'package:smartpark/features/parking/presentation/widgets/admin_bay_fields.dart';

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
  String? _bayName;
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
      final sensors = await staffRows(
        'virtual_sensors',
        equals: {'slot_id': id},
        limit: 1,
      );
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
      setState(() {
        _slot = slot;
        _bayName = 'Bay ${facilityText(slot['code'])}';
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    }
  }

  Future<void> _save() async {
    final slot = _slot;
    final width = int.tryParse(_width.text.trim());
    final length = int.tryParse(_length.text.trim());
    if (slot == null ||
        width == null ||
        length == null ||
        _code.text.trim().isEmpty) {
      setState(() => _message = 'Enter a code and positive dimensions.');
      return;
    }
    final code = _code.text.trim();
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().saveSlot(
        id: '${slot['id']}',
        facilityId: '${slot['facility_id']}',
        floorId: '${slot['floor_id']}',
        zoneId: '${slot['zone_id']}',
        code: code,
        slotType: _type,
        availability: _availability,
        widthCm: width,
        lengthCm: length,
        geometry: slot['geometry'] is Map
            ? Map<String, dynamic>.from(slot['geometry'] as Map)
            : const {'x': 40, 'y': 40, 'width': 80, 'height': 48},
      );
      if (_device.text.trim().isNotEmpty) {
        await const StaffOperations().assignSensor(
          slotId: '${slot['id']}',
          deviceId: _device.text.trim(),
        );
      }
      if (mounted) {
        setState(() {
          _bayName = 'Bay $code';
          _message = 'Bay saved.';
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
    _code.dispose();
    _width.dispose();
    _length.dispose();
    _device.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feedback = AdminFacilityNotice(
      message: _message,
      tone: _message == 'Bay saved.'
          ? FacilityTone.positive
          : FacilityTone.error,
    );
    return AdminFacilityWorkspace(
      title: _bayName ?? 'Bay details',
      eyebrow: 'Parking bays / Bay details',
      description:
          'Review the bay’s dimensions, operational availability, and virtual sensor.',
      icon: Icons.local_parking_outlined,
      body: _slot == null
          ? (_message == null
                ? const AdminFacilityLoading('Loading bay details…')
                : feedback)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AdminFacilityNotice(
                  message:
                      'An active reservation or session blocks changes to the code, type, zone, and availability. Dimensions and the sensor can still be reviewed.',
                  tone: FacilityTone.attention,
                  icon: Icons.lock_outline,
                ),
                AdminBayFields(
                  code: _code,
                  width: _width,
                  length: _length,
                  device: _device,
                  type: _type,
                  availability: _availability,
                  onTypeChanged: (value) =>
                      setState(() => _type = value ?? 'car'),
                  onAvailabilityChanged: (value) =>
                      setState(() => _availability = value ?? 'available'),
                ),
                const SizedBox(height: 16),
                feedback,
                AdminFacilitySubmit(
                  label: 'Save bay',
                  onPressed: _save,
                  saving: _saving,
                ),
              ],
            ),
    );
  }
}
