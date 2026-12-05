import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';

class AdminParkingSlotsScreen extends ConsumerWidget {
  const AdminParkingSlotsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities = ref.watch(facilitiesProvider);
    return AdminFacilityWorkspace(
      title: 'Parking slots',
      eyebrow: 'Parking infrastructure / Bay inventory',
      description:
          'Review bays by facility. Occupancy, reservations, sensor health, and operational availability are tracked separately.',
      icon: Icons.local_parking_rounded,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go(RoutePaths.adminAddSlot),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add bay'),
        ),
        OutlinedButton.icon(
          onPressed: () => context.go(RoutePaths.adminLayoutEditor),
          icon: const Icon(Icons.dashboard_customize_outlined),
          label: const Text('Layout editor'),
        ),
      ],
      body: facilities.when(
        loading: () => const AdminFacilityLoading('Loading facilities…'),
        error: (error, _) => AdminFacilityNotice(
          message: error.toString(),
          tone: FacilityTone.error,
          icon: Icons.error_outline,
        ),
        data: (items) => items.isEmpty
            ? const AdminFacilityNotice(
                message: 'No facilities are visible for this account.',
              )
            : Column(
                children: [
                  for (final facility in items)
                    Padding(
                      key: ValueKey(facility.id),
                      padding: const EdgeInsets.only(bottom: 14),
                      child: AdminFacilityPanel(
                        title: facility.name,
                        icon: Icons.apartment_outlined,
                        child: _FacilitySlots(facilityId: facility.id),
                      ),
                    ),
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
      loading: () => const AdminFacilityLoading('Loading bays…'),
      error: (error, _) => AdminFacilityNotice(
        message: error.toString(),
        tone: FacilityTone.error,
        icon: Icons.error_outline,
      ),
      data: (items) => items.isEmpty
          ? const AdminFacilityNotice(
              message: 'No bays are available for this facility.',
            )
          : AdminFacilityGrid(
              minWidth: 315,
              maxColumns: 3,
              children: [
                for (final slot in items)
                  _BayCard(
                    key: ValueKey(slot.id),
                    slot: slot,
                    onOpen: () => context.go(
                      RoutePaths.adminSlotDetails.replaceFirst(
                        ':slotId',
                        slot.id,
                      ),
                    ),
                    onToggle: () async {
                      final next = slot.operationalAvailability == 'available'
                          ? 'out_of_service'
                          : 'available';
                      try {
                        await ref
                            .read(parkingSlotRepositoryProvider)
                            .updateOperational(slot.id, next);
                        if (context.mounted) {
                          ref.invalidate(facilitySlotsProvider(facilityId));
                        }
                      } on ApiException catch (error) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error.message)),
                          );
                        }
                      }
                    },
                  ),
              ],
            ),
    );
  }
}

class _BayCard extends StatelessWidget {
  const _BayCard({
    required this.slot,
    required this.onOpen,
    required this.onToggle,
    super.key,
  });

  final ParkingSlot slot;
  final VoidCallback onOpen;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final available = slot.operationalAvailability == 'available';
    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onOpen,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          slot.code,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colors.secondary,
                      ),
                    ],
                  ),
                  Text(
                    facilityWords(slot.type.name),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      AdminFacilityTag(
                        'Operations: ${facilityWords(slot.operationalAvailability)}',
                        tone: available
                            ? FacilityTone.positive
                            : FacilityTone.attention,
                        icon: available
                            ? Icons.check_circle_outline
                            : Icons.do_not_disturb_on_outlined,
                      ),
                      AdminFacilityTag(
                        'Occupancy: ${facilityWords(slot.occupancy.name)}',
                      ),
                      AdminFacilityTag(
                        'Reservation: ${facilityWords(slot.reservationStatus.name)}',
                      ),
                      AdminFacilityTag(
                        'Sensor: ${facilityWords(slot.sensorHealth.name)}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 1),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: TextButton.icon(
                onPressed: onToggle,
                icon: Icon(
                  available
                      ? Icons.pause_circle_outline
                      : Icons.play_circle_outline,
                  size: 18,
                ),
                label: Text(available ? 'Disable' : 'Enable'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
