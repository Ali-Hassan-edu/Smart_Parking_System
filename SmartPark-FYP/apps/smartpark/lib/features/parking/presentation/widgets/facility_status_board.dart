import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';

class FacilityStatusBoard extends ConsumerWidget {
  const FacilityStatusBoard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities = ref.watch(facilitiesProvider);
    final facility = facilities.maybeWhen(
      data: (items) {
        for (final item in items) {
          if (item.name == 'SmartPark Central') {
            return item;
          }
        }
        return items.isEmpty ? null : items.first;
      },
      orElse: () => null,
    );
    final slots = ref.watch(facilitySlotsProvider(facility?.id ?? ''));
    return slots.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text(error.toString())),
      data: (items) {
        final occupied = items
            .where((slot) => slot.occupancy == OccupancyStatus.occupied)
            .length;
        final reserved = items
            .where((slot) => slot.reservationStatus.name == 'reserved')
            .length;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(facility?.name ?? 'Facility'),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '${items.length - occupied - reserved} available · $reserved reserved · $occupied occupied',
            ),
            const SizedBox(height: AppSpacing.md),
            ParkingBayBoard(
              slots: items,
              onSelected: (_) {},
            ),
            const SizedBox(height: AppSpacing.md),
            const Text(
              'Bay colors follow confirmed occupancy. A visual change does not reserve a slot.',
              style: TextStyle(color: AppColors.onSurface),
            ),
          ],
        );
      },
    );
  }
}
