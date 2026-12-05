import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/supabase_live_sync.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/operator_dashboard/presentation/providers/operator_feed_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/simulation/presentation/widgets/simulation_stage.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

/// Full-page yard for staff. The map is the page, not a small card.
class YardWorkspace extends ConsumerWidget {
  const YardWorkspace({this.adminView = false, this.twin = false, super.key});

  final bool adminView;
  final bool twin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(supabaseLiveSyncProvider);
    final role = ref.watch(authSessionControllerProvider).session?.role;
    final facilities = ref.watch(staffFacilitiesProvider);
    final facility = ref.watch(staffYardFacilityProvider);
    final slotData = facility == null
        ? null
        : ref.watch(facilitySlotsProvider(facility.id));
    final slots = slotData?.valueOrNull ?? const <ParkingSlot>[];
    final reserved = slots
        .where(
          (slot) =>
              slot.reservationStatus.name == 'reserved' &&
              slot.occupancy != OccupancyStatus.occupied,
        )
        .length;
    final occupied = slots
        .where((slot) => slot.occupancy == OccupancyStatus.occupied)
        .length;
    final free = slots.where(slotCanBeReserved).length;
    final loadFailed = facilities.hasError || slotData?.hasError == true;
    final hasMap = facility != null && slots.isNotEmpty;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final liveLabel = switch (live) {
      'subscribed' => 'Live updates',
      'idle' || 'connecting' => 'Connecting…',
      _ => 'Live updates offline',
    };
    void refresh() {
      ref.invalidate(staffFacilitiesProvider);
      if (facility != null) {
        ref.invalidate(facilitySlotsProvider(facility.id));
      }
    }

    final overview = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (adminView) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    facility?.name ?? 'Parking yard',
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    twin
                        ? 'Run controlled scenarios and watch the yard reflect confirmed events.'
                        : 'Inspect published bays, authorized vehicle movement, and the gate queue.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => context.go(
                          twin
                              ? RoutePaths.simulationScenarios
                              : RoutePaths.adminGateControl,
                        ),
                        icon: Icon(
                          twin
                              ? Icons.route_outlined
                              : Icons.sensor_door_outlined,
                        ),
                        label: Text(twin ? 'Scenarios' : 'Gate control'),
                      ),
                      TextButton.icon(
                        onPressed: () => context.go(
                          twin
                              ? RoutePaths.simulationEventLogs
                              : RoutePaths.adminGateLogs,
                        ),
                        icon: const Icon(Icons.history_outlined),
                        label: Text(twin ? 'Simulation log' : 'Gate log'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (hasMap)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Stat(
                label: 'Total bays',
                value: slots.length,
                color: AppColors.accent,
              ),
              _Stat(label: 'Free', value: free, color: AppColors.available),
              _Stat(
                label: 'Reserved',
                value: reserved,
                color: AppColors.reserved,
              ),
              _Stat(
                label: 'Occupied',
                value: occupied,
                color: AppColors.occupied,
              ),
              _Stat(
                label: 'Unavailable',
                value: slots.length - free - reserved - occupied,
                color: AppColors.offline,
              ),
            ],
          ),
        if (role == UserRole.operator)
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => context.go(RoutePaths.operatorDashboard),
                child: const Text('Gate operations'),
              ),
              TextButton(
                onPressed: () => context.go(RoutePaths.operatorVerifyTicket),
                child: const Text('Check a pass'),
              ),
              TextButton(
                onPressed: () =>
                    context.go(RoutePaths.operatorWalkInRegistration),
                child: const Text('Manual entry'),
              ),
              TextButton(
                onPressed: () => context.go(RoutePaths.operatorActivityLogs),
                child: const Text('Activity logs'),
              ),
            ],
          ),
        if (loadFailed)
          TextButton.icon(
            onPressed: refresh,
            icon: const Icon(Icons.refresh),
            label: Text(
              hasMap ? 'Retry refreshing bay data' : 'Retry loading the yard',
            ),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: adminView ? null : AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(
          adminView
              ? (twin ? 'Digital twin' : 'Live yard')
              : facility?.name ?? 'Parking yard',
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (adminView)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Center(
                child: Tooltip(
                  message: liveLabel,
                  child: AnimatedContainer(
                    duration: AdminConsoleTheme.motionOf(context),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: live == 'subscribed'
                          ? scheme.primaryContainer
                          : scheme.surface,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          live == 'subscribed'
                              ? Icons.sensors
                              : Icons.sensors_off,
                          size: 16,
                          color: scheme.primary,
                        ),
                        if (MediaQuery.sizeOf(context).width > 440) ...[
                          const SizedBox(width: 6),
                          Text(liveLabel, style: theme.textTheme.labelMedium),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: Text(
                  liveLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: live == 'subscribed'
                        ? AppColors.accent
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: hasMap
          ? SimulationStage(
              key: ValueKey(facility.id),
              facilityId: facility.id,
              slots: slots,
              fixturesEnabled: facility.name == 'SmartPark Central',
              reduceMotion:
                  adminView && MediaQuery.disableAnimationsOf(context),
              overview: overview,
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                overview,
                const SizedBox(height: 16),
                if (loadFailed)
                  const Text('The yard could not be loaded.')
                else if (facilities.isLoading || slotData?.isLoading == true)
                  const Center(child: CircularProgressIndicator())
                else
                  Text(
                    facility == null
                        ? 'No active staff facility is available.'
                        : 'No bays are published for this facility.',
                  ),
              ],
            ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.circle, size: 10, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text('$label $value', style: theme.textTheme.labelLarge),
          ),
        ],
      ),
    );
  }
}
