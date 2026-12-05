import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';

class ParkingBayBoard extends StatelessWidget {
  const ParkingBayBoard({
    required this.slots,
    required this.onSelected,
    this.selectedId,
    super.key,
  });

  final List<ParkingSlot> slots;
  final String? selectedId;
  final ValueChanged<ParkingSlot> onSelected;

  static bool canPlot(ParkingSlot slot) =>
      [
        slot.x,
        slot.y,
        slot.width,
        slot.height,
      ].every((value) => value.isFinite) &&
      slot.width > 0 &&
      slot.height > 0;

  @override
  Widget build(BuildContext context) {
    final plotted = slots.where(canPlot).toList();
    var left = 0.0;
    var top = 0.0;
    var right = YardDesign.width;
    var bottom = YardDesign.height;
    for (final slot in plotted) {
      left = math.min(left, slot.x);
      top = math.min(top, slot.y);
      right = math.max(right, slot.x + slot.width);
      bottom = math.max(bottom, slot.y + slot.height);
    }
    return AspectRatio(
      aspectRatio: YardDesign.aspect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: plotted.isEmpty
            ? const Center(
                child: Text(
                  'No bay positions published',
                  style: TextStyle(color: AppColors.onPrimary),
                ),
              )
            : FittedBox(
                fit: BoxFit.contain,
                child: SizedBox(
                  width: right - left + 24,
                  height: bottom - top + 24,
                  child: Stack(
                    children: [
                      Positioned(
                        left: 28 - left,
                        top: 204 - top,
                        width: YardDesign.width - 32,
                        height: 36,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.primaryContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('ENTRY', style: _laneText),
                                Text('EXIT', style: _laneText),
                              ],
                            ),
                          ),
                        ),
                      ),
                      for (final slot in plotted)
                        Positioned(
                          left: slot.x - left + 12,
                          top: slot.y - top + 12,
                          width: slot.width,
                          height: slot.height,
                          child: _Bay(
                            key: ValueKey('map-bay-${slot.id}'),
                            slot: slot,
                            selected: slot.id == selectedId,
                            onTap: () => onSelected(slot),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  static const _laneText = TextStyle(
    color: AppColors.onPrimary,
    letterSpacing: 1.2,
    fontSize: 18,
    fontWeight: FontWeight.w600,
  );
}

class _Bay extends StatelessWidget {
  const _Bay({
    required this.slot,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final ParkingSlot slot;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = _color(slot);
    return Material(
      color: color.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? AppColors.accent : color,
              width: selected ? 2 : 1,
            ),
          ),
          padding: const EdgeInsets.all(4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              slot.code,
              style: const TextStyle(
                fontSize: 22,
                color: AppColors.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Color _color(ParkingSlot slot) {
  if (slot.operationalAvailability != 'available') {
    return AppColors.offline;
  }
  if (slot.occupancy == OccupancyStatus.occupied) {
    return AppColors.occupied;
  }
  if (slot.reservationStatus.name == 'reserved') {
    return AppColors.reserved;
  }
  return AppColors.available;
}

bool slotCanBeReserved(ParkingSlot slot) {
  return slot.operationalAvailability == 'available' &&
      slot.occupancy != OccupancyStatus.occupied &&
      slot.reservationStatus.name == 'available';
}
