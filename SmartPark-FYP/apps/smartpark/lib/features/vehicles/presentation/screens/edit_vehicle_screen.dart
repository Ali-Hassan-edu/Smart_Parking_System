import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/features/vehicles/presentation/widgets/vehicle_form.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class EditVehicleScreen extends ConsumerWidget {
  const EditVehicleScreen({this.vehicleId, super.key});

  final String? vehicleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(myVehiclesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Edit vehicle'),
      ),
      body: vehicles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) {
          final vehicle = items.cast<Vehicle?>().firstWhere(
            (item) => item?.id == vehicleId,
            orElse: () => null,
          );
          if (vehicle == null) {
            return const Center(child: Text('Vehicle was not found.'));
          }
          return VehicleForm(
            plateNumber: vehicle.plateNumber,
            make: vehicle.make,
            modelName: vehicle.modelName,
            color: vehicle.color,
            nickname: vehicle.nickname ?? '',
            isDefault: vehicle.isDefault,
            type: vehicle.type,
            submitLabel: 'Save changes',
            onSubmit:
                ({
                  required plateNumber,
                  required make,
                  required modelName,
                  required color,
                  required nickname,
                  required isDefault,
                  required type,
                }) async {
                  try {
                    await ref
                        .read(vehicleRepositoryProvider)
                        .updateVehicle(
                          Vehicle(
                            id: vehicle.id,
                            userId: vehicle.userId,
                            plateNumber: plateNumber,
                            type: type,
                            createdAt: vehicle.createdAt,
                            updatedAt: DateTime.now(),
                            make: make,
                            modelName: modelName,
                            color: color,
                            nickname: nickname,
                            isDefault: isDefault,
                          ),
                        );
                    ref.invalidate(myVehiclesProvider);
                    if (context.mounted) {
                      _leave(context);
                    }
                  } on ApiException catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(error.message)));
                    }
                  } catch (_) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Could not save the vehicle. Try again.',
                          ),
                        ),
                      );
                    }
                  }
                },
          );
        },
      ),
    );
  }
}

void _leave(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Vehicle saved.')));
  if (context.canPop()) {
    context.pop();
  } else {
    context.go(RoutePaths.myVehicles);
  }
}
