import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/simulation/presentation/widgets/live_fleet_map.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class OperatorDashboardScreen extends ConsumerWidget {
  const OperatorDashboardScreen({super.key});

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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          onPressed: openOperatorMenu,
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Operator'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authSessionControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go(RoutePaths.login);
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            facility?.name ?? 'Assigned facility',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'Gate authorization stays on the server. This board shows confirmed occupancy only.',
          ),
          const SizedBox(height: AppSpacing.md),
          slots.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(error.toString()),
            data: (items) {
              final occupied = items
                  .where((slot) => slot.occupancy == OccupancyStatus.occupied)
                  .length;
              return Text(
                '${items.length} slots · $occupied occupied',
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          const LiveFleetMap(staffView: true),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Live parking',
            onPressed: () => context.go(RoutePaths.operatorLiveParking),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Simulation',
            onPressed: () => context.go(RoutePaths.operatorSimulator),
          ),
        ],
      ),
    );
  }
}
