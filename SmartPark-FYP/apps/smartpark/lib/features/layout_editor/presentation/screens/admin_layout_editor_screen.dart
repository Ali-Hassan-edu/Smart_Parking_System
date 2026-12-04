import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminLayoutEditorScreen extends StatefulWidget {
  const AdminLayoutEditorScreen({super.key});

  @override
  State<AdminLayoutEditorScreen> createState() => _AdminLayoutEditorScreenState();
}

class _AdminLayoutEditorScreenState extends State<AdminLayoutEditorScreen> {
  List<Map<String, dynamic>> _facilities = [];
  List<Map<String, dynamic>> _floors = [];
  List<Map<String, dynamic>> _slots = [];
  List<Map<String, dynamic>> _gates = [];
  String? _facilityId;
  String? _floorId;
  String? _selectedSlotId;
  var _preview = false;
  var _loading = true;
  var _saving = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _loadFacilities();
  }

  Future<void> _loadFacilities() async {
    try {
      final facilities = await staffRows('facilities', columns: 'id, name', orderBy: 'name');
      if (!mounted) {
        return;
      }
      setState(() {
        _facilities = facilities;
        _loading = false;
      });
    } on ApiException catch (error) {
      setState(() {
        _loading = false;
        _message = error.message;
      });
    }
  }

  Future<void> _loadFloor() async {
    if (_facilityId == null) {
      return;
    }
    final floors = await staffRows('parking_floors', columns: 'id, facility_id, name', equals: {'facility_id': _facilityId!});
    final floorId = floors.any((floor) => floor['id'] == _floorId) ? _floorId : (floors.isEmpty ? null : '${floors.first['id']}');
    final slots = floorId == null
        ? <Map<String, dynamic>>[]
        : await staffRows('parking_slots', equals: {'floor_id': floorId}, limit: 200);
    final gates = await staffRows('gates', equals: {'facility_id': _facilityId!}, limit: 20);
    if (!mounted) {
      return;
    }
    setState(() {
      _floors = floors;
      _floorId = floorId;
      _slots = slots;
      _gates = gates;
    });
  }

  Map<String, dynamic> _geometry(Map<String, dynamic> row) {
    final geometry = row['geometry'];
    if (geometry is Map) {
      return Map<String, dynamic>.from(geometry);
    }
    return {'x': 40, 'y': 40, 'width': 80, 'height': 48};
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      for (final slot in _slots) {
        await const StaffOperations().saveSlot(
          id: '${slot['id']}',
          facilityId: '${slot['facility_id']}',
          floorId: '${slot['floor_id']}',
          zoneId: '${slot['zone_id']}',
          code: '${slot['code']}',
          slotType: '${slot['slot_type']}',
          availability: '${slot['operational_availability']}',
          widthCm: (slot['width_cm'] as num).toInt(),
          lengthCm: (slot['length_cm'] as num).toInt(),
          geometry: _geometry(slot),
        );
      }
      for (final gate in _gates) {
        await const StaffOperations().saveGate(
          id: '${gate['id']}',
          facilityId: '${gate['facility_id']}',
          code: '${gate['code']}',
          direction: '${gate['direction']}',
          geometry: _geometry(gate),
        );
      }
      setState(() => _message = 'Layout saved. The driver map uses these positions.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _slots.where((slot) => slot['id'] == _selectedSlotId).toList();
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Layout editor')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
                  decoration: const InputDecoration(labelText: 'Facility'),
                  items: [for (final item in _facilities) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
                  onChanged: (value) async {
                    setState(() => _facilityId = value);
                    await _loadFloor();
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: _floors.any((item) => item['id'] == _floorId) ? _floorId : null,
                  decoration: const InputDecoration(labelText: 'Floor'),
                  items: [for (final item in _floors) DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}'))],
                  onChanged: (value) async {
                    setState(() => _floorId = value);
                    await _loadFloor();
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                if (_preview)
                  ParkingBayBoard(
                    slots: [for (final slot in _slots) _asEntity(slot)],
                    selectedId: _selectedSlotId,
                    onSelected: (slot) => setState(() => _selectedSlotId = slot.id),
                  )
                else
                  _EditorCanvas(
                    slots: _slots,
                    selectedId: _selectedSlotId,
                    onSelect: (id) => setState(() => _selectedSlotId = id),
                    onMove: (id, dx, dy) {
                      setState(() {
                        final slot = _slots.firstWhere((item) => item['id'] == id);
                        final geometry = _geometry(slot);
                        geometry['x'] = ((geometry['x'] as num?)?.toDouble() ?? 40) + dx;
                        geometry['y'] = ((geometry['y'] as num?)?.toDouble() ?? 40) + dy;
                        slot['geometry'] = geometry;
                      });
                    },
                  ),
                const SizedBox(height: AppSpacing.sm),
                if (selected.isNotEmpty) ...[
                  Text('Selected ${selected.first['code']}'),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('w-${selected.first['id']}-${_geometry(selected.first)['width']}'),
                          initialValue: '${_geometry(selected.first)['width'] ?? 80}',
                          decoration: const InputDecoration(labelText: 'Width'),
                          onChanged: (value) {
                            final geometry = _geometry(selected.first);
                            geometry['width'] = double.tryParse(value) ?? 80;
                            selected.first['geometry'] = geometry;
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: TextFormField(
                          key: ValueKey('h-${selected.first['id']}-${_geometry(selected.first)['height']}'),
                          initialValue: '${_geometry(selected.first)['height'] ?? 48}',
                          decoration: const InputDecoration(labelText: 'Height'),
                          onChanged: (value) {
                            final geometry = _geometry(selected.first);
                            geometry['height'] = double.tryParse(value) ?? 48;
                            selected.first['geometry'] = geometry;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),
                for (final gate in _gates)
                  ListTile(
                    title: Text('${gate['code']} · ${gate['direction']}'),
                    subtitle: Text('x ${_geometry(gate)['x'] ?? 0} · y ${_geometry(gate)['y'] ?? 0}'),
                    trailing: IconButton(
                      tooltip: 'Nudge gate',
                      onPressed: () {
                        final geometry = _geometry(gate);
                        geometry['x'] = ((geometry['x'] as num?)?.toDouble() ?? 20) + 12;
                        gate['geometry'] = geometry;
                        setState(() {});
                      },
                      icon: const Icon(Icons.east),
                    ),
                  ),
                if (_message != null) Text(_message!),
                const SizedBox(height: AppSpacing.md),
                OutlinedButton(
                  onPressed: () => setState(() => _preview = !_preview),
                  child: Text(_preview ? 'Edit positions' : 'Preview shared layout'),
                ),
                const SizedBox(height: AppSpacing.sm),
                PrimaryButton(label: _saving ? 'Saving' : 'Save layout', onPressed: _saving ? null : _save),
              ],
            ),
    );
  }

  ParkingSlot _asEntity(Map<String, dynamic> row) {
    final geometry = _geometry(row);
    return ParkingSlot(
      id: '${row['id']}',
      facilityId: '${row['facility_id']}',
      floorId: '${row['floor_id']}',
      zoneId: '${row['zone_id']}',
      code: '${row['code']}',
      type: SlotType.values.byName('${row['slot_type']}'),
      reservationStatus: SlotStatus.available,
      occupancy: row['physical_occupancy'] == 'occupied' ? OccupancyStatus.occupied : OccupancyStatus.empty,
      sensorHealth: SensorHealthStatus.healthy,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      operationalAvailability: '${row['operational_availability']}',
      x: (geometry['x'] as num?)?.toDouble() ?? 0,
      y: (geometry['y'] as num?)?.toDouble() ?? 0,
      width: (geometry['width'] as num?)?.toDouble() ?? 0,
      height: (geometry['height'] as num?)?.toDouble() ?? 0,
    );
  }
}

class _EditorCanvas extends StatelessWidget {
  const _EditorCanvas({
    required this.slots,
    required this.selectedId,
    required this.onSelect,
    required this.onMove,
  });

  final List<Map<String, dynamic>> slots;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final void Function(String id, double dx, double dy) onMove;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: YardDesign.aspect,
      child: DecoratedBox(
        decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(16)),
        child: LayoutBuilder(
          builder: (context, constraints) {
            double scaleX(num value) => (value / YardDesign.width) * constraints.maxWidth;
            double scaleY(num value) => (value / YardDesign.height) * constraints.maxHeight;
            return Stack(
              children: [
                for (final slot in slots)
                  Positioned(
                    left: scaleX(((slot['geometry'] as Map?)?['x'] as num?) ?? 40),
                    top: scaleY(((slot['geometry'] as Map?)?['y'] as num?) ?? 40),
                    width: 72,
                    height: 48,
                    child: GestureDetector(
                      onTap: () => onSelect('${slot['id']}'),
                      onPanUpdate: (details) => onMove(
                        '${slot['id']}',
                        details.delta.dx * YardDesign.width / constraints.maxWidth,
                        details.delta.dy * YardDesign.height / constraints.maxHeight,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: slot['id'] == selectedId ? AppColors.secondaryContainer : AppColors.surface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(child: Text('${slot['code']}', style: const TextStyle(fontSize: 11))),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
