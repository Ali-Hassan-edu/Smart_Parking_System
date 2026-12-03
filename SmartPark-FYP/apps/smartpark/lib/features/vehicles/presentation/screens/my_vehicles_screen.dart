import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class MyVehiclesScreen extends ConsumerWidget {
  const MyVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(myVehiclesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('My vehicles')),
      body: vehicles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const Text('Manage the vehicles used for reservations.'),
            const SizedBox(height: AppSpacing.md),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.only(bottom: AppSpacing.md),
                child: Text('No vehicles registered yet. Add one before reserving a bay.'),
              ),
            for (final vehicle in items) _VehicleRow(vehicle: vehicle),
            PrimaryButton(
              label: 'Add vehicle',
              icon: Icons.add,
              onPressed: () => context.go(RoutePaths.addVehicle),
            ),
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
    final title = [vehicle.make, vehicle.modelName].where((part) => part.isNotEmpty).join(' ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.secondaryContainer,
                  child: Icon(
                    vehicle.type.name == 'motorcycle' ? Icons.two_wheeler : Icons.directions_car_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title.isEmpty ? vehicle.plateNumber : title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(vehicle.type.name),
                    ],
                  ),
                ),
                if (vehicle.isDefault)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text('Default', style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(vehicle.plateNumber, style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1)),
            ),
            if (!vehicle.isDefault)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () async {
                    await ref.read(vehicleRepositoryProvider).updateVehicle(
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
                    ref.invalidate(myVehiclesProvider);
                  },
                  child: const Text('Make default'),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.go(RoutePaths.editVehicle.replaceFirst(':vehicleId', vehicle.id)),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: const Color(0xFFF8D7D7), foregroundColor: AppColors.occupied),
                    onPressed: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Remove vehicle?'),
                          content: Text('${vehicle.plateNumber} will be removed from your account. An active reservation keeps the vehicle.'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
                            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
                          ],
                        ),
                      );
                      if (confirmed != true) {
                        return;
                      }
                      await ref.read(vehicleRepositoryProvider).deleteVehicle(vehicle.id);
                      ref.invalidate(myVehiclesProvider);
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
