import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';

class StitchBayCard extends StatelessWidget {
  const StitchBayCard({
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
    final reservable = slotCanBeReserved(slot);
    final occupied = slot.occupancy == OccupancyStatus.occupied;
    final reserved = slot.reservationStatus.name == 'reserved';
    final color = occupied
        ? AppColors.occupied
        : reserved
        ? AppColors.reserved
        : reservable
        ? AppColors.available
        : AppColors.offline;
    final label = occupied
        ? 'Occupied'
        : reserved
        ? 'Reserved'
        : reservable
        ? 'Free'
        : 'Offline';
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 132),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.secondary : AppColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    slot.code,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.onSurface),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Icon(
                slot.type.name == 'motorcycle' ? Icons.two_wheeler : Icons.directions_car_outlined,
                color: color,
                size: 36,
              ),
              const SizedBox(height: 8),
              Text(
                slot.type.name,
                style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
