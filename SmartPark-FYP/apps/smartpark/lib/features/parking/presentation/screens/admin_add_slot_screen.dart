import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';
import 'package:smartpark/features/parking/presentation/widgets/admin_bay_fields.dart';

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
      staffRows(
        'parking_floors',
        columns: 'id, facility_id, name',
        orderBy: 'name',
      ),
      staffRows(
        'parking_zones',
        columns: 'id, facility_id, floor_id, code',
        orderBy: 'code',
      ),
    ]);
  }

  Future<void> _save() async {
    final width = int.tryParse(_width.text.trim());
    final length = int.tryParse(_length.text.trim());
    if (_facilityId == null ||
        _floorId == null ||
        _zoneId == null ||
        _code.text.trim().isEmpty ||
        width == null ||
        length == null) {
      setState(
        () => _message =
            'Choose facility, floor, and zone, then enter a code and dimensions.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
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
        await const StaffOperations().assignSensor(
          slotId: slotId,
          deviceId: _device.text.trim(),
        );
      }
      if (mounted) setState(() => _message = 'Bay saved.');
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
    return AdminFacilityWorkspace(
      title: 'Add parking bay',
      eyebrow: 'Parking bays / New bay',
      description:
          'Place a bay in the facility hierarchy and set its dimensions, availability, and optional sensor.',
      icon: Icons.add_box_outlined,
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminFacilityNotice(
                    message: '${snapshot.error}',
                    tone: FacilityTone.error,
                    icon: Icons.error_outline,
                  )
                : const AdminFacilityLoading(
                    'Loading facilities, floors, and zones…',
                  );
          }
          final facilities = snapshot.data![0];
          final floors = snapshot.data![1]
              .where((row) => row['facility_id'] == _facilityId)
              .toList();
          final zones = snapshot.data![2]
              .where((row) => row['floor_id'] == _floorId)
              .toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AdminFacilityPanel(
                title: 'Bay location',
                icon: Icons.pin_drop_outlined,
                child: AdminFacilityGrid(
                  minWidth: 225,
                  maxColumns: 3,
                  children: [
                    AdminFacilityChoice(
                      label: 'Facility',
                      value: _facilityId,
                      options: {
                        for (final item in facilities)
                          '${item['id']}': facilityText(item['name']),
                      },
                      onChanged: (value) => setState(() {
                        _facilityId = value;
                        _floorId = null;
                        _zoneId = null;
                      }),
                    ),
                    AdminFacilityChoice(
                      label: 'Floor',
                      value: _floorId,
                      options: {
                        for (final item in floors)
                          '${item['id']}': facilityText(item['name']),
                      },
                      hint: _facilityId == null
                          ? 'Choose a facility first.'
                          : floors.isEmpty
                          ? 'No floors at this facility.'
                          : null,
                      onChanged: (value) => setState(() {
                        _floorId = value;
                        _zoneId = null;
                      }),
                    ),
                    AdminFacilityChoice(
                      label: 'Zone',
                      value: _zoneId,
                      options: {
                        for (final item in zones)
                          '${item['id']}': facilityText(item['code']),
                      },
                      hint: _floorId == null
                          ? 'Choose a floor first.'
                          : zones.isEmpty
                          ? 'No zones on this floor.'
                          : null,
                      onChanged: (value) => setState(() => _zoneId = value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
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
              AdminFacilityNotice(
                message: _message,
                tone: _message == 'Bay saved.'
                    ? FacilityTone.positive
                    : FacilityTone.error,
              ),
              AdminFacilitySubmit(
                label: 'Save bay',
                onPressed: _save,
                saving: _saving,
              ),
            ],
          );
        },
      ),
    );
  }
}
