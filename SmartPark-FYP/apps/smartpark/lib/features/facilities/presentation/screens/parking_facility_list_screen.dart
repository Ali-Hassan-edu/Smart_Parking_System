import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingFacilityListScreen extends ConsumerWidget {
  const ParkingFacilityListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities = ref.watch(facilitiesProvider);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Facilities')),
      body: facilities.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('No facilities are available.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final facility = items[index];
              return ListTile(
                title: Text(facility.name),
                subtitle: Text(facility.address),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(
                  RoutePaths.liveParkingMap.replaceFirst(
                    ':facilityId',
                    facility.id,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
