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

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: YardDesign.aspect,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                Positioned(
                  left: constraints.maxWidth * 0.08,
                  right: constraints.maxWidth * 0.08,
                  top: constraints.maxHeight * 0.42,
                  height: constraints.maxHeight * 0.16,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Center(
                      child: Text(
                        'ENTRY                         EXIT',
                        style: TextStyle(
                          color: AppColors.onPrimary,
                          letterSpacing: 1.2,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                for (final slot in slots)
                  Positioned(
                    left: _x(slot, constraints.maxWidth),
                    top: _y(slot, constraints.maxHeight),
                    width: 72,
                    height: 52,
                    child: _Bay(
                      slot: slot,
                      selected: slot.id == selectedId,
                      onTap: () => onSelected(slot),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _x(ParkingSlot slot, double width) {
    final raw = slot.x == 0 ? 40.0 : slot.x;
    return (raw / YardDesign.width) * width;
  }

  double _y(ParkingSlot slot, double height) {
    final raw = slot.y == 0 ? 40.0 : slot.y;
    return (raw / YardDesign.height) * height;
  }
}

class _Bay extends StatelessWidget {
  const _Bay({
    required this.slot,
    required this.selected,
    required this.onTap,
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
          child: Text(
            slot.code,
            style: const TextStyle(
              color: AppColors.onPrimary,
              fontWeight: FontWeight.w700,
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
