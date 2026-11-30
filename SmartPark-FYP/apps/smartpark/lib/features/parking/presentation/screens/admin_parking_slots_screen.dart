import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';

class AdminParkingSlotsScreen extends ConsumerWidget {
  const AdminParkingSlotsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities = ref.watch(facilitiesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Parking slots')),
      body: facilities.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            for (final facility in items) ...[
              Text(
                facility.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              _FacilitySlots(facilityId: facility.id),
              const SizedBox(height: AppSpacing.lg),
            ],
          ],
        ),
      ),
    );
  }
}

class _FacilitySlots extends ConsumerWidget {
  const _FacilitySlots({required this.facilityId});

  final String facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(facilitySlotsProvider(facilityId));
    return slots.when(
      loading: () => const LinearProgressIndicator(),
      error: (error, _) => Text(error.toString()),
      data: (items) => Column(
        children: [
          for (final slot in items)
            ListTile(
              title: Text('${slot.code} · ${slot.type.name}'),
              subtitle: Text(
                'Occupied: ${slot.occupancy.name}. Reserved: ${slot.reservationStatus.name}. Operational: ${slot.operationalAvailability}. Sensor: ${slot.sensorHealth.name}.',
              ),
              trailing: TextButton(
                onPressed: () async {
                  final next = slot.operationalAvailability == 'available'
                      ? 'out_of_service'
                      : 'available';
                  try {
                    await ref
                        .read(parkingSlotRepositoryProvider)
                        .updateOperational(slot.id, next);
                    ref.invalidate(facilitySlotsProvider(facilityId));
                  } on ApiException catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.message)));
                    }
                  }
                },
                child: Text(
                  slot.operationalAvailability == 'available'
                      ? 'Disable'
                      : 'Enable',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
