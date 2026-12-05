import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

class AdminZonesScreen extends StatefulWidget {
  const AdminZonesScreen({super.key});

  @override
  State<AdminZonesScreen> createState() => _AdminZonesScreenState();
}

class _AdminZonesScreenState extends State<AdminZonesScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _editorKey = GlobalKey();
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
      staffRows(
        'parking_floors',
        columns: 'id, facility_id, name',
        orderBy: 'name',
      ),
      staffRows(
        'parking_zones',
        columns: 'id, facility_id, floor_id, code, name, vehicle_class',
        orderBy: 'code',
      ),
    ]);
  }

  Future<void> _save() async {
    if (_facilityId == null ||
        _floorId == null ||
        _code.text.trim().isEmpty ||
        _name.text.trim().isEmpty) {
      setState(
        () => _message =
            'Choose a facility and floor, then enter a code and name.',
      );
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().saveZone(
        id: _editingId,
        facilityId: _facilityId!,
        floorId: _floorId!,
        code: _code.text.trim(),
        name: _name.text.trim(),
        vehicleClass: _vehicleClass,
      );
      if (!mounted) return;
      _code.clear();
      _name.clear();
      _editingId = null;
      setState(() {
        _message = 'Zone saved.';
        _reload();
      });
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
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminFacilityWorkspace(
      title: 'Zones',
      eyebrow: 'Parking infrastructure / Allocation',
      description:
          'Group bays on each floor and specify the vehicle class each zone serves.',
      icon: Icons.grid_view_rounded,
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminFacilityLoading('Loading zones…');
          }
          if (snapshot.hasError) {
            return AdminFacilityNotice(
              message: '${snapshot.error}',
              tone: FacilityTone.error,
              icon: Icons.error_outline,
            );
          }
          final facilities = snapshot.data![0];
          final allFloors = snapshot.data![1];
          final floors = allFloors.where(
            (floor) => floor['facility_id'] == _facilityId,
          );
          final zones = snapshot.data![2];
          return AdminFacilityGrid(
            minWidth: 350,
            children: [
              AdminFacilityPanel(
                key: _editorKey,
                title: _editingId == null ? 'Add zone' : 'Edit zone',
                icon: _editingId == null
                    ? Icons.add_rounded
                    : Icons.edit_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      }),
                    ),
                    const SizedBox(height: 14),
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
                      onChanged: (value) => setState(() => _floorId = value),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _code,
                      decoration: const InputDecoration(
                        labelText: 'Zone code',
                        hintText: 'e.g. A',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _name,
                      decoration: const InputDecoration(labelText: 'Zone name'),
                    ),
                    const SizedBox(height: 14),
                    AdminFacilityChoice(
                      label: 'Vehicle class',
                      value: _vehicleClass,
                      options: {
                        'car': 'Car',
                        'motorcycle': 'Motorcycle',
                        'ev': 'EV',
                        if (!const [
                          'car',
                          'motorcycle',
                          'ev',
                        ].contains(_vehicleClass))
                          _vehicleClass: facilityWords(_vehicleClass),
                      },
                      onChanged: (value) =>
                          setState(() => _vehicleClass = value ?? 'car'),
                    ),
                    const SizedBox(height: 14),
                    AdminFacilityNotice(
                      message: _message,
                      tone: switch (_message) {
                        'Zone saved.' => FacilityTone.positive,
                        _ when _message?.startsWith('Editing ') ?? false =>
                          FacilityTone.neutral,
                        _ => FacilityTone.error,
                      },
                    ),
                    AdminFacilitySubmit(
                      label: 'Save zone',
                      onPressed: _save,
                      saving: _saving,
                    ),
                  ],
                ),
              ),
              AdminFacilityPanel(
                title: 'Zone directory',
                icon: Icons.grid_view_outlined,
                description:
                    '${zones.length} ${zones.length == 1 ? 'zone' : 'zones'}',
                child: Column(
                  children: [
                    if (zones.isEmpty)
                      const AdminFacilityNotice(
                        message: 'No zones are available.',
                      ),
                    for (final zone in zones)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AdminFacilityEntry(
                          title:
                              '${facilityText(zone['code'], 'No code')} · ${facilityText(zone['name'], 'Unnamed zone')}',
                          subtitle:
                              '${facilityNameOf(facilities, zone['facility_id'], 'Facility not listed')} · '
                              '${facilityNameOf(allFloors, zone['floor_id'], 'Floor not listed')} · ${facilityWords(zone['vehicle_class'])}',
                          icon: Icons.grid_view_outlined,
                          selected: _editingId == '${zone['id']}',
                          edit: true,
                          onTap: () {
                            setState(() {
                              _editingId = '${zone['id']}';
                              _facilityId = '${zone['facility_id']}';
                              _floorId = '${zone['floor_id']}';
                              _code.text = '${zone['code']}';
                              _name.text = '${zone['name']}';
                              _vehicleClass = '${zone['vehicle_class']}';
                              _message = 'Editing ${zone['code']}';
                            });
                            final editor = _editorKey.currentContext;
                            if (editor != null) {
                              Scrollable.ensureVisible(
                                editor,
                                duration: facilityMotion(context),
                                curve: Curves.easeOut,
                                alignmentPolicy: ScrollPositionAlignmentPolicy
                                    .keepVisibleAtStart,
                              );
                            }
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
