import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

/// Availability for the live facility. Reserving still happens on the driver home grid.
class ParkingSlotSelectionScreen extends ConsumerWidget {
  const ParkingSlotSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facility = ref.watch(facilitiesProvider).asData?.value.where((item) => item.isActive).firstOrNull;
    if (facility == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final slots = ref.watch(facilitySlotsProvider(facility.id));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Parking availability')),
      body: slots.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (items) {
          final occupied = items.where((slot) => slot.occupancy == OccupancyStatus.occupied).length;
          final reserved = items.where((slot) => slot.reservationStatus.name == 'reserved').length;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(facility.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary)),
              const SizedBox(height: 8),
              Text('${items.length} bays · ${items.length - occupied} not occupied · $reserved reserved · $occupied occupied'),
              const SizedBox(height: 12),
              if (items.isEmpty)
                const Text('No bays are published for this location.')
              else
                ParkingBayBoard(slots: items, onSelected: (_) => context.go(RoutePaths.driverHome)),
              const SizedBox(height: 16),
              PrimaryButton(
                label: 'Reserve on the bay list',
                icon: Icons.local_parking,
                onPressed: () => context.go(RoutePaths.driverHome),
              ),
            ],
          );
        },
      ),
    );
  }
}
