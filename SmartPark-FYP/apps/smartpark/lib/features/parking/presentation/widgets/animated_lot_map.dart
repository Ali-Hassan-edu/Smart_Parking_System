import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';

class AnimatedLotMap extends StatefulWidget {
  const AnimatedLotMap({
    required this.slots,
    required this.onSelected,
    this.reservedSlotIds = const {},
    super.key,
  });

  final List<ParkingSlot> slots;
  final ValueChanged<ParkingSlot> onSelected;
  final Set<String> reservedSlotIds;

  @override
  State<AnimatedLotMap> createState() => _AnimatedLotMapState();
}

class _AnimatedLotMapState extends State<AnimatedLotMap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  final _mapKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bays = [
      for (final slot in widget.slots)
        TwinBay(
          code: slot.code,
          rect: Rect.fromLTWH(
            slot.x == 0 ? 40 : slot.x,
            slot.y == 0 ? 40 : slot.y,
            slot.width == 0 ? 80 : slot.width,
            slot.height == 0 ? 48 : slot.height,
          ),
          occupied: slot.occupancy == OccupancyStatus.occupied,
          reserved: slot.reservationStatus.name == 'reserved' || widget.reservedSlotIds.contains(slot.id),
          bike: slot.type == SlotType.motorcycle,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedBuilder(
          animation: _pulse,
          builder: (context, _) {
            return AspectRatio(
              aspectRatio: YardDesign.aspect,
              child: GestureDetector(
                key: _mapKey,
                onTapUp: (details) => _select(details.globalPosition),
                child: CustomPaint(
                  painter: TwinPainter(
                    bays: bays,
                    vehicle: Offset.zero,
                    rotation: 0,
                    showVehicle: false,
                    entryOpen: 0,
                    exitOpen: 0,
                    route: const [],
                    pulse: _pulse.value,
                    showSensors: true,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
        const Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            _Key(color: AppColors.available, label: 'Available'),
            _Key(color: AppColors.reserved, label: 'Reserved'),
            _Key(color: AppColors.occupied, label: 'Occupied'),
          ],
        ),
      ],
    );
  }

  void _select(Offset global) {
    final render = _mapKey.currentContext?.findRenderObject();
    if (render is! RenderBox) {
      return;
    }
    final local = render.globalToLocal(global);
    final width = render.size.width;
    final height = render.size.height;
    if (width == 0 || height == 0) {
      return;
    }
    final design = Offset(local.dx / width * YardDesign.width, local.dy / height * YardDesign.height);
    for (final slot in widget.slots) {
      final rect = Rect.fromLTWH(
        slot.x == 0 ? 40 : slot.x,
        slot.y == 0 ? 40 : slot.y,
        slot.width == 0 ? 80 : slot.width,
        slot.height == 0 ? 48 : slot.height,
      );
      if (rect.contains(design)) {
        widget.onSelected(slot);
        return;
      }
    }
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}
