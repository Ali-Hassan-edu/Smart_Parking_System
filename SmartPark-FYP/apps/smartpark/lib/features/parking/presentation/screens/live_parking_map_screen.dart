import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/providers/socket_provider.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';

class LiveParkingMapScreen extends ConsumerWidget {
  const LiveParkingMapScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = facilityId ?? '';
    if (id.isNotEmpty) {
      ref.read(socketServiceProvider).joinFacility(id);
    }
    final slots = ref.watch(facilitySlotsProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('Live map')),
      body: slots.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) {
          final available = items
              .where(
                (slot) =>
                    slot.occupancy == OccupancyStatus.empty &&
                    slot.operationalAvailability == 'available' &&
                    slot.reservationStatus.name == 'available',
              )
              .length;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text('Available now: $available of ${items.length}'),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [for (final slot in items) _SlotTile(slot: slot)],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SlotTile extends StatelessWidget {
  const _SlotTile({required this.slot});

  final ParkingSlot slot;

  @override
  Widget build(BuildContext context) {
    final color = slot.operationalAvailability != 'available'
        ? AppColors.offline
        : slot.occupancy == OccupancyStatus.occupied
        ? AppColors.occupied
        : slot.reservationStatus.name == 'reserved'
        ? AppColors.reserved
        : AppColors.available;
    return InkWell(
      onTap: slot.operationalAvailability == 'available'
          ? () => context.go(
              '${RoutePaths.createBooking}?facilityId=${slot.facilityId}&slotId=${slot.id}',
            )
          : null,
      child: Container(
        width: 120,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          border: Border.all(color: color),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(slot.code, style: Theme.of(context).textTheme.titleMedium),
            Text(slot.type.name),
            Text(slot.occupancy.name),
            Text(slot.reservationStatus.name),
          ],
        ),
      ),
    );
  }
}
