import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';

class AdminLayoutEditorScreen extends StatefulWidget {
  const AdminLayoutEditorScreen({super.key});

  @override
  State<AdminLayoutEditorScreen> createState() =>
      _AdminLayoutEditorScreenState();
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
      final facilities = await staffRows(
        'facilities',
        columns: 'id, name',
        orderBy: 'name',
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _facilities = facilities;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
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
    final floors = await staffRows(
      'parking_floors',
      columns: 'id, facility_id, name',
      equals: {'facility_id': _facilityId!},
    );
    final floorId = floors.any((floor) => floor['id'] == _floorId)
        ? _floorId
        : (floors.isEmpty ? null : '${floors.first['id']}');
    final slots = floorId == null
        ? <Map<String, dynamic>>[]
        : await staffRows(
            'parking_slots',
            equals: {'floor_id': floorId},
            limit: 200,
          );
    final gates = await staffRows(
      'gates',
      equals: {'facility_id': _facilityId!},
      limit: 20,
    );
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
    setState(() {
      _saving = true;
      _message = null;
    });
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
      if (mounted) {
        setState(
          () => _message = 'Layout saved. The driver map uses these positions.',
        );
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
  Widget build(BuildContext context) {
    final selected = _slots
        .where((slot) => slot['id'] == _selectedSlotId)
        .firstOrNull;
    return AdminFacilityWorkspace(
      title: 'Layout editor',
      eyebrow: 'Parking bays / Map geometry',
      description:
          'Arrange bay and gate positions, then preview how the layout will appear on the driver map.',
      icon: Icons.dashboard_customize_outlined,
      body: _loading
          ? const AdminFacilityLoading('Loading facilities…')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AdminFacilityPanel(
                  title: 'Layout location',
                  icon: Icons.layers_outlined,
                  child: AdminFacilityGrid(
                    minWidth: 250,
                    children: [
                      AdminFacilityChoice(
                        label: 'Facility',
                        value: _facilityId,
                        options: {
                          for (final item in _facilities)
                            '${item['id']}': facilityText(item['name']),
                        },
                        onChanged: (value) async {
                          setState(() => _facilityId = value);
                          await _loadFloor();
                        },
                      ),
                      AdminFacilityChoice(
                        label: 'Floor',
                        value: _floorId,
                        options: {
                          for (final item in _floors)
                            '${item['id']}': facilityText(item['name']),
                        },
                        hint: _facilityId == null
                            ? 'Choose a facility first.'
                            : null,
                        onChanged: (value) async {
                          setState(() => _floorId = value);
                          await _loadFloor();
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AdminFacilityPanel(
                  title: _preview ? 'Driver map preview' : 'Position canvas',
                  icon: _preview
                      ? Icons.visibility_outlined
                      : Icons.open_with_rounded,
                  description: _preview
                      ? 'Preview the shared bay positions.'
                      : 'Drag a bay to move it, or select it to edit its map size.',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 10,
                        runSpacing: 8,
                        children: [
                          AdminFacilityTag(
                            _preview ? 'Preview mode' : 'Edit mode',
                            tone: _preview
                                ? FacilityTone.neutral
                                : FacilityTone.positive,
                          ),
                          AdminFacilityTag(
                            '${_slots.length} ${_slots.length == 1 ? 'bay' : 'bays'}',
                          ),
                          OutlinedButton.icon(
                            onPressed: () =>
                                setState(() => _preview = !_preview),
                            icon: Icon(
                              _preview
                                  ? Icons.edit_outlined
                                  : Icons.visibility_outlined,
                            ),
                            label: Text(
                              _preview
                                  ? 'Edit positions'
                                  : 'Preview shared layout',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_preview)
                        ParkingBayBoard(
                          slots: [for (final slot in _slots) _asEntity(slot)],
                          selectedId: _selectedSlotId,
                          onSelected: (slot) =>
                              setState(() => _selectedSlotId = slot.id),
                        )
                      else
                        _EditorCanvas(
                          slots: _slots,
                          emptyLabel: _floorId == null
                              ? 'Select a floor to see its layout.'
                              : 'No bays on this floor.',
                          selectedId: _selectedSlotId,
                          onSelect: (id) =>
                              setState(() => _selectedSlotId = id),
                          onMove: (id, dx, dy) {
                            setState(() {
                              final slot = _slots.firstWhere(
                                (item) => item['id'] == id,
                              );
                              final geometry = _geometry(slot);
                              geometry['x'] =
                                  ((geometry['x'] as num?)?.toDouble() ?? 40) +
                                  dx;
                              geometry['y'] =
                                  ((geometry['y'] as num?)?.toDouble() ?? 40) +
                                  dy;
                              slot['geometry'] = geometry;
                            });
                          },
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                AdminFacilityGrid(
                  minWidth: 340,
                  children: [
                    AdminFacilityPanel(
                      title: 'Bay dimensions',
                      icon: Icons.straighten_rounded,
                      description:
                          'These dimensions affect the map display, not the physical bay.',
                      child: selected == null
                          ? const AdminFacilityNotice(
                              message: 'Select a bay on the map.',
                            )
                          : _BayGeometry(
                              row: selected,
                              geometry: _geometry(selected),
                              onChange: (field, value) {
                                final geometry = _geometry(selected);
                                geometry[field] = value;
                                selected['geometry'] = geometry;
                              },
                            ),
                    ),
                    AdminFacilityPanel(
                      title: 'Gates',
                      icon: Icons.door_sliding_outlined,
                      description:
                          'Nudge a gate to move it 12 units to the right.',
                      child: Column(
                        children: [
                          if (_gates.isEmpty)
                            const AdminFacilityNotice(
                              message:
                                  'No gates are visible for this facility.',
                            ),
                          for (final gate in _gates)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(facilityText(gate['code'], 'Gate')),
                              subtitle: Text(
                                '${facilityWords(gate['direction'])} · '
                                'X ${_coordinate(_geometry(gate)['x'])} / Y ${_coordinate(_geometry(gate)['y'])}',
                              ),
                              trailing: IconButton.outlined(
                                tooltip: 'Nudge gate',
                                onPressed: () {
                                  final geometry = _geometry(gate);
                                  geometry['x'] =
                                      ((geometry['x'] as num?)?.toDouble() ??
                                          20) +
                                      12;
                                  gate['geometry'] = geometry;
                                  setState(() {});
                                },
                                icon: const Icon(Icons.east_rounded),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AdminFacilityNotice(
                  message: _message,
                  tone: _message?.startsWith('Layout saved.') ?? false
                      ? FacilityTone.positive
                      : FacilityTone.error,
                ),
                AdminFacilitySubmit(
                  label: 'Save layout',
                  onPressed: _save,
                  saving: _saving,
                ),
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
      occupancy: row['physical_occupancy'] == 'occupied'
          ? OccupancyStatus.occupied
          : OccupancyStatus.empty,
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

String _coordinate(Object? value) {
  if (value is! num || !value.isFinite) return '—';
  return value == value.roundToDouble()
      ? value.toStringAsFixed(0)
      : value.toStringAsFixed(1);
}

class _BayGeometry extends StatelessWidget {
  const _BayGeometry({
    required this.row,
    required this.geometry,
    required this.onChange,
  });

  final Map<String, dynamic> row, geometry;
  final void Function(String field, double value) onChange;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AdminFacilityTag(
          'Selected ${facilityText(row['code'])}',
          tone: FacilityTone.positive,
        ),
        const SizedBox(height: 12),
        AdminFacilityGrid(
          minWidth: 120,
          children: [
            TextFormField(
              key: ValueKey('w-${row['id']}-${geometry['width']}'),
              initialValue: '${geometry['width'] ?? 80}',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Width'),
              onChanged: (value) =>
                  onChange('width', double.tryParse(value) ?? 80),
            ),
            TextFormField(
              key: ValueKey('h-${row['id']}-${geometry['height']}'),
              initialValue: '${geometry['height'] ?? 48}',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(labelText: 'Height'),
              onChanged: (value) =>
                  onChange('height', double.tryParse(value) ?? 48),
            ),
          ],
        ),
      ],
    );
  }
}

class _EditorCanvas extends StatelessWidget {
  const _EditorCanvas({
    required this.slots,
    required this.emptyLabel,
    required this.selectedId,
    required this.onSelect,
    required this.onMove,
  });

  final List<Map<String, dynamic>> slots;
  final String emptyLabel;
  final String? selectedId;
  final ValueChanged<String> onSelect;
  final void Function(String id, double dx, double dy) onMove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AspectRatio(
      aspectRatio: YardDesign.aspect,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: ColoredBox(
          color: colors.inverseSurface,
          child: CustomPaint(
            painter: _LayoutGrid(
              colors.onInverseSurface.withValues(alpha: .14),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                double scaleX(num value) =>
                    (value / YardDesign.width) * constraints.maxWidth;
                double scaleY(num value) =>
                    (value / YardDesign.height) * constraints.maxHeight;
                return Stack(
                  children: [
                    if (slots.isEmpty)
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Text(
                            emptyLabel,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onInverseSurface,
                            ),
                          ),
                        ),
                      ),
                    for (final slot in slots)
                      Positioned(
                        key: ValueKey(slot['id']),
                        left: scaleX(
                          ((slot['geometry'] as Map?)?['x'] as num?) ?? 40,
                        ),
                        top: scaleY(
                          ((slot['geometry'] as Map?)?['y'] as num?) ?? 40,
                        ),
                        width: 72,
                        height: 48,
                        child: _CanvasBay(
                          code: '${slot['code']}',
                          selected: slot['id'] == selectedId,
                          onSelect: () => onSelect('${slot['id']}'),
                          onDrag: (details) => onMove(
                            '${slot['id']}',
                            details.delta.dx *
                                YardDesign.width /
                                constraints.maxWidth,
                            details.delta.dy *
                                YardDesign.height /
                                constraints.maxHeight,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _CanvasBay extends StatelessWidget {
  const _CanvasBay({
    required this.code,
    required this.selected,
    required this.onSelect,
    required this.onDrag,
  });

  final String code;
  final bool selected;
  final VoidCallback onSelect;
  final GestureDragUpdateCallback onDrag;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(8);
    return Semantics(
      selected: selected,
      child: GestureDetector(
        onPanUpdate: onDrag,
        child: AnimatedContainer(
          duration: facilityMotion(context),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            borderRadius: radius,
            color: selected ? colors.secondaryContainer : colors.surface,
            border: Border.all(
              color: selected ? colors.secondary : colors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: onSelect,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: selected
                          ? colors.onSecondaryContainer
                          : colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LayoutGrid extends CustomPainter {
  const _LayoutGrid(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()..color = color;
    for (var i = 1; i < 20; i++) {
      final x = size.width * i / 20;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), pen);
    }
    for (var i = 1; i < 10; i++) {
      final y = size.height * i / 10;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pen);
    }
  }

  @override
  bool shouldRepaint(_LayoutGrid oldDelegate) => oldDelegate.color != color;
}
