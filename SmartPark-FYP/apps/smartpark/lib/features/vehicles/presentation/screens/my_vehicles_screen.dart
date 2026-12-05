import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class MyVehiclesScreen extends ConsumerWidget {
  const MyVehiclesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vehicles = ref.watch(myVehiclesProvider);
    final count = vehicles.valueOrNull?.length ?? 0;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('My vehicles'),
      ),
      floatingActionButton: PressableScale(
        onTap: () {},
        child: FloatingActionButton.extended(
          onPressed: () => context.push(RoutePaths.addVehicle),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Add vehicle'),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(myVehiclesProvider.future),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                100,
              ),
              children: [
                StaggeredEntrance(
                  index: 0,
                  child: HeroBanner(
                    eyebrow: 'Garage',
                    title: 'Your vehicles',
                    subtitle:
                        'Each reservation uses one registered vehicle. The default one is picked first.',
                    icon: Icons.garage_outlined,
                    trailing: _CountBadge(count: count),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                ...vehicles.when(
                  loading: () => [
                    for (var i = 0; i < 2; i++) const _VehicleSkeleton(),
                  ],
                  error: (error, _) => [
                    _Notice(
                      icon: Icons.cloud_off_outlined,
                      title: 'Could not load vehicles',
                      body: error is ApiException
                          ? error.message
                          : 'Check your connection and try again.',
                      action: TextButton.icon(
                        onPressed: () => ref.invalidate(myVehiclesProvider),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ),
                  ],
                  data: (items) => items.isEmpty
                      ? [
                          const StaggeredEntrance(
                            index: 1,
                            child: _Notice(
                              icon: Icons.directions_car_filled_outlined,
                              title: 'No vehicles yet',
                              body:
                                  'Add the car, EV or motorcycle you park with before reserving a bay.',
                            ),
                          ),
                        ]
                      : [
                          for (final (index, vehicle) in items.indexed)
                            StaggeredEntrance(
                              key: ValueKey(vehicle.id),
                              index: index + 1,
                              child: _VehicleCard(vehicle: vehicle),
                            ),
                        ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          AnimatedNumber(
            value: count.toDouble(),
            format: (v) => v.round().toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'saved',
            style: TextStyle(color: AppColors.secondaryContainer, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _VehicleCard extends ConsumerStatefulWidget {
  const _VehicleCard({required this.vehicle});

  final Vehicle vehicle;

  @override
  ConsumerState<_VehicleCard> createState() => _VehicleCardState();
}

class _VehicleCardState extends ConsumerState<_VehicleCard> {
  String? _busy;

  Vehicle get vehicle => widget.vehicle;

  Future<bool> _run(String action, Future<void> Function() task) async {
    if (_busy != null) return false;
    setState(() => _busy = action);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await task();
      ref.invalidate(myVehiclesProvider);
      return true;
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(error.message)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Something went wrong. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    return false;
  }

  Future<bool> _makeDefault() => _run('default', () async {
    await ref
        .read(vehicleRepositoryProvider)
        .updateVehicle(
          Vehicle(
            id: vehicle.id,
            userId: vehicle.userId,
            plateNumber: vehicle.plateNumber,
            type: vehicle.type,
            createdAt: vehicle.createdAt,
            updatedAt: DateTime.now(),
            make: vehicle.make,
            modelName: vehicle.modelName,
            color: vehicle.color,
            nickname: vehicle.nickname,
            isDefault: true,
          ),
        );
  });

  Future<void> _remove() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.delete_outline, color: AppColors.occupied),
        title: const Text('Remove vehicle?'),
        content: Text(
          '${vehicle.plateNumber} will no longer be available for new reservations. Past visits and receipts are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.occupied),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final removed = await _run(
      'remove',
      () => ref.read(vehicleRepositoryProvider).deleteVehicle(vehicle.id),
    );
    if (removed) {
      messenger.showSnackBar(
        SnackBar(content: Text('${vehicle.plateNumber} removed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = [
      vehicle.make,
      vehicle.modelName,
    ].where((part) => part.isNotEmpty).join(' ');
    final nickname = vehicle.nickname?.trim() ?? '';
    final details = [
      _typeLabel(vehicle.type),
      if (vehicle.color.isNotEmpty) vehicle.color,
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: vehicle.isDefault ? AppColors.accent : AppColors.border,
            width: vehicle.isDefault ? 1.6 : 1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0F0B1C30),
              blurRadius: 18,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.accent],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(_typeIcon(vehicle.type), color: Colors.white),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nickname.isNotEmpty
                              ? nickname
                              : (title.isEmpty
                                    ? 'My ${_typeLabel(vehicle.type).toLowerCase()}'
                                    : title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          nickname.isNotEmpty && title.isNotEmpty
                              ? '$title · $details'
                              : details,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (child, animation) =>
                        ScaleTransition(scale: animation, child: child),
                    child: vehicle.isDefault
                        ? Container(
                            key: const ValueKey('default'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 14,
                                  color: AppColors.secondary,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Default',
                                  style: TextStyle(
                                    color: AppColors.secondary,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : const SizedBox.shrink(key: ValueKey('plain')),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _Plate(text: vehicle.plateNumber),
              const SizedBox(height: 14),
              Row(
                children: [
                  if (!vehicle.isDefault) ...[
                    Expanded(
                      child: _ActionButton(
                        icon: Icons.star_outline_rounded,
                        label: 'Default',
                        busy: _busy == 'default',
                        onPressed: _busy == null ? _makeDefault : null,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.edit_outlined,
                      label: 'Edit',
                      onPressed: _busy == null
                          ? () => context.push(
                              RoutePaths.editVehicle.replaceFirst(
                                ':vehicleId',
                                vehicle.id,
                              ),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _ActionButton(
                      icon: Icons.delete_outline,
                      label: 'Remove',
                      danger: true,
                      busy: _busy == 'remove',
                      onPressed: _busy == null ? _remove : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEA),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1F2937), width: 1.6),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.secondary,
              borderRadius: BorderRadius.circular(5),
            ),
            child: const Text(
              'PK',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              text.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                letterSpacing: 3,
                color: Color(0xFF111827),
              ),
            ),
          ),
          const SizedBox(width: 26),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.danger = false,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool danger;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final color = danger ? AppColors.occupied : AppColors.primary;
    return PressableScale(
      onTap: onPressed,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          backgroundColor: danger
              ? const Color(0xFFFDF1F1)
              : AppColors.surfaceLow,
          side: BorderSide(color: color.withValues(alpha: 0.25)),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        icon: busy
            ? SizedBox.square(
                dimension: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: color),
              )
            : Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.icon,
    required this.title,
    required this.body,
    this.action,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: AppColors.secondaryContainer.withValues(
              alpha: 0.6,
            ),
            child: Icon(icon, size: 30, color: AppColors.secondary),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.secondaryText),
          ),
          if (action != null) ...[const SizedBox(height: 8), action!],
        ],
      ),
    );
  }
}

class _VehicleSkeleton extends StatelessWidget {
  const _VehicleSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
    );
  }
}

String _typeLabel(VehicleType type) => switch (type) {
  VehicleType.car => 'Car',
  VehicleType.motorcycle => 'Motorcycle',
  VehicleType.ev => 'Electric',
  _ => 'Vehicle',
};

IconData _typeIcon(VehicleType type) => switch (type) {
  VehicleType.car => Icons.directions_car_filled,
  VehicleType.motorcycle => Icons.two_wheeler,
  VehicleType.ev => Icons.electric_car,
  _ => Icons.directions_car_filled,
};
