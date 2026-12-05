import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/features/vehicles/presentation/widgets/vehicle_form.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AddVehicleScreen extends ConsumerWidget {
  const AddVehicleScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Add vehicle'),
      ),
      body: VehicleForm(
        submitLabel: 'Add vehicle',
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
              final userId =
                  ref.read(authSessionControllerProvider).session?.userId ?? '';
              try {
                await ref
                    .read(vehicleRepositoryProvider)
                    .saveVehicle(
                      Vehicle(
                        id: '',
                        userId: userId,
                        plateNumber: plateNumber,
                        type: type,
                        createdAt: DateTime.now(),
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
                      content: Text('Could not save the vehicle. Try again.'),
                    ),
                  );
                }
              }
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
