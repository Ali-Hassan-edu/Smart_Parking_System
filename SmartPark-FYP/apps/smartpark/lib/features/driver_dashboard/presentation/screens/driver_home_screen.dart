import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(authSessionControllerProvider).session?.fullName;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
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
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(name == null || name.isEmpty ? 'Driver' : name),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Facilities',
            onPressed: () => context.go(RoutePaths.parkingFacilityList),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'My vehicles',
            onPressed: () => context.go(RoutePaths.myVehicles),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'My bookings',
            onPressed: () => context.go(RoutePaths.myBookings),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Create booking',
            onPressed: () => context.go(RoutePaths.createBooking),
          ),
        ],
      ),
    );
  }
}
