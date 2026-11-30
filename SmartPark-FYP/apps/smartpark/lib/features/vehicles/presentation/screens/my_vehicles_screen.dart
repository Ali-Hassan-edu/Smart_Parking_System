import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class MyVehiclesScreen extends ConsumerWidget {
  const MyVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(myVehiclesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My vehicles')),
      body: vehicles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            PrimaryButton(
              label: 'Add vehicle',
              onPressed: () => context.go(RoutePaths.addVehicle),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final vehicle in items) _VehicleRow(vehicle: vehicle),
          ],
        ),
      ),
    );
  }
}

class _VehicleRow extends ConsumerWidget {
  const _VehicleRow({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      title: Text(
        '${vehicle.plateNumber}${vehicle.isDefault ? ' (default)' : ''}',
      ),
      subtitle: Text(
        '${vehicle.type.name} ${vehicle.make} ${vehicle.modelName} ${vehicle.color}',
      ),
      trailing: PopupMenuButton<String>(
        onSelected: (action) async {
          final repository = ref.read(vehicleRepositoryProvider);
          if (action == 'default') {
            await repository.updateVehicle(
              Vehicle(
                id: vehicle.id,
                userId: vehicle.userId,
                plateNumber: vehicle.plateNumber,
                type: vehicle.type,
                createdAt: vehicle.createdAt,
                updatedAt: vehicle.updatedAt,
                make: vehicle.make,
                modelName: vehicle.modelName,
                color: vehicle.color,
                isDefault: true,
              ),
            );
          } else if (action == 'delete') {
            await repository.deleteVehicle(vehicle.id);
          } else if (action == 'edit') {
            if (context.mounted) {
              context.go(
                RoutePaths.editVehicle.replaceFirst(':vehicleId', vehicle.id),
              );
            }
          }
          ref.invalidate(myVehiclesProvider);
        },
        itemBuilder: (context) => const [
          PopupMenuItem(value: 'edit', child: Text('Edit')),
          PopupMenuItem(value: 'default', child: Text('Make default')),
          PopupMenuItem(value: 'delete', child: Text('Remove')),
        ],
      ),
    );
  }
}
