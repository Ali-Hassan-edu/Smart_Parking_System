import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/motion/screen_entrance.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class LiveParkingMapScreen extends ConsumerStatefulWidget {
  const LiveParkingMapScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  ConsumerState<LiveParkingMapScreen> createState() =>
      _LiveParkingMapScreenState();
}

class _LiveParkingMapScreenState extends ConsumerState<LiveParkingMapScreen> {
  String? _selectedId;
  String _filter = 'all';
  bool _showList = false;
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final scale = _transform.value.entry(0, 0);
    final bounded = (scale * factor).clamp(1.0, 3.2);
    final next = bounded == 1
        ? Matrix4.identity()
        : (Matrix4.copy(_transform.value)
            ..scaleByDouble(bounded / scale, bounded / scale, 1, 1));
    _transform.value = next;
  }

  @override
  Widget build(BuildContext context) {
    final slots = ref.watch(facilitySlotsProvider(widget.facilityId ?? ''));
    final facility = ref
        .watch(facilitiesProvider)
        .valueOrNull
        ?.where((item) => item.id == widget.facilityId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Live parking'),
      ),
      body: slots.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: TextButton(
            onPressed: () =>
                ref.invalidate(facilitySlotsProvider(widget.facilityId ?? '')),
            child: const Text('Could not load the parking map · Retry'),
          ),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('No bays are published for this location.'),
            );
          }
          final available = items.where(slotCanBeReserved).length;
          final occupied = items
              .where((slot) => slot.occupancy == OccupancyStatus.occupied)
              .length;
          final reserved = items
              .where(
                (slot) =>
                    slot.occupancy != OccupancyStatus.occupied &&
                    slot.reservationStatus.name == 'reserved',
              )
              .length;
          final visible = items.where((slot) {
            if (_filter == 'car') {
              return slot.type == SlotType.car || slot.type == SlotType.ev;
            }
            if (_filter == 'motorcycle') {
              return slot.type == SlotType.motorcycle;
            }
            return true;
          }).toList()..sort((a, b) => a.code.compareTo(b.code));
          final canPlot = visible.any(ParkingBayBoard.canPlot);
          ParkingSlot? selected;
          for (final slot in visible) {
            if (slot.id == _selectedId) {
              selected = slot;
            }
          }
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(
                    facility?.name ?? 'Parking availability',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Check availability and select a bay to see its details.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      _Count(
                        color: AppColors.available,
                        label: 'Available $available',
                      ),
                      _Count(
                        color: AppColors.reserved,
                        label: 'Reserved $reserved',
                      ),
                      _Count(
                        color: AppColors.occupied,
                        label: 'Occupied $occupied',
                      ),
                      if (items.length > available + reserved + occupied)
                        _Count(
                          color: AppColors.offline,
                          label:
                              'Unavailable ${items.length - available - reserved - occupied}',
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (visible.isEmpty)
                    const Text('No bays match this vehicle filter.'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    children: [
                      ChoiceChip(
                        label: Text('All (${items.length})'),
                        selected: _filter == 'all',
                        onSelected: (_) => setState(() => _filter = 'all'),
                      ),
                      ChoiceChip(
                        label: const Text('Car'),
                        selected: _filter == 'car',
                        onSelected: (_) => setState(() => _filter = 'car'),
                      ),
                      ChoiceChip(
                        label: const Text('Motorcycle'),
                        selected: _filter == 'motorcycle',
                        onSelected: (_) =>
                            setState(() => _filter = 'motorcycle'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Map'),
                        avatar: const Icon(Icons.map_outlined),
                        selected: !_showList,
                        onSelected: (_) => setState(() => _showList = false),
                      ),
                      ChoiceChip(
                        label: const Text('Bay list'),
                        avatar: const Icon(Icons.view_list_outlined),
                        selected: _showList,
                        onSelected: (_) => setState(() => _showList = true),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_showList && visible.isNotEmpty)
                    for (final slot in visible)
                      Card(
                        margin: const EdgeInsets.only(bottom: 6),
                        child: ListTile(
                          title: Text('Bay ${slot.code}'),
                          subtitle: Text(
                            '${_vehicleLabel(slot.type)} · ${_bayStatus(slot)}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => context.push(
                            RoutePaths.parkingSlotDetails.replaceFirst(
                              ':slotId',
                              slot.id,
                            ),
                          ),
                        ),
                      ),
                  if (!_showList && visible.isNotEmpty && !canPlot)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'A map is not published for these bays.',
                      ),
                      subtitle: const Text(
                        'You can still check availability in the bay list.',
                      ),
                      onTap: () => setState(() => _showList = true),
                    ),
                  if (!_showList && canPlot) ...[
                    Row(
                      children: [
                        const Expanded(child: Text('Pinch to zoom')),
                        IconButton(
                          tooltip: 'Zoom out',
                          onPressed: () => _zoom(0.8),
                          icon: const Icon(Icons.remove),
                        ),
                        IconButton(
                          tooltip: 'Fit map',
                          onPressed: () =>
                              _transform.value = Matrix4.identity(),
                          icon: const Icon(Icons.fit_screen),
                        ),
                        IconButton(
                          tooltip: 'Zoom in',
                          onPressed: () => _zoom(1.25),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: YardDesign.aspect,
                        child: InteractiveViewer(
                          transformationController: _transform,
                          minScale: 1,
                          maxScale: 3.2,
                          child: ParkingBayBoard(
                            slots: visible,
                            selectedId: _selectedId,
                            onSelected: (slot) =>
                                setState(() => _selectedId = slot.id),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (selected == null)
                      const Text(
                        'Tap a bay on the map or switch to Bay list for larger controls.',
                      )
                    else
                      ScreenEntrance(
                        token: selected.id,
                        child: _Selection(slot: selected),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return StatusBadge(label: label, color: color);
  }
}

class _Selection extends StatefulWidget {
  const _Selection({required this.slot});

  final ParkingSlot slot;

  @override
  State<_Selection> createState() => _SelectionState();
}

class _SelectionState extends State<_Selection> {
  late Future<String> _rate = _loadRate();

  @override
  void didUpdateWidget(covariant _Selection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slot.id != widget.slot.id ||
        oldWidget.slot.type != widget.slot.type) {
      _rate = _loadRate();
    }
  }

  Future<String> _loadRate() {
    final slot = widget.slot;
    final vehicleClass = slot.type == SlotType.motorcycle
        ? 'motorcycle'
        : 'car';
    return SupabaseGateway.guard(() async {
      final rows = await SupabaseGateway.requireClient()
          .from('pricing_rules')
          .select('first_hour_minor, next_hour_minor')
          .eq('facility_id', slot.facilityId)
          .eq('vehicle_class', vehicleClass)
          .eq('enabled', true)
          .order('effective_from', ascending: false)
          .limit(1);
      if (rows.isEmpty) {
        return 'No rate is published for this vehicle type.';
      }
      final row = rows.first;
      final first = ((row['first_hour_minor'] as num?) ?? 0) / 100;
      final next = ((row['next_hour_minor'] as num?) ?? 0) / 100;
      return 'PKR ${first.toStringAsFixed(0)} for the first hour, then PKR ${next.toStringAsFixed(0)} per hour.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final slot = widget.slot;
    final reservable = slotCanBeReserved(slot);
    final occupied = slot.occupancy == OccupancyStatus.occupied;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bay ${slot.code}',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(
            occupied
                ? 'This bay is occupied and cannot be reserved.'
                : reservable
                ? 'Available for a new reservation. The hold lasts 15 minutes after arrival.'
                : 'This bay is reserved or out of service.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(_vehicleLabel(slot.type)),
          const SizedBox(height: AppSpacing.sm),
          FutureBuilder<String>(
            future: _rate,
            builder: (context, snapshot) => snapshot.hasError
                ? TextButton(
                    onPressed: () => setState(() => _rate = _loadRate()),
                    child: const Text(
                      'Could not load the published rate · Retry',
                    ),
                  )
                : Text(snapshot.data ?? 'Loading the published rate.'),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: reservable ? 'Reserve this bay' : 'Not available',
            onPressed: reservable
                ? () => context.go(
                    '${RoutePaths.createBooking}?facilityId=${slot.facilityId}&slotId=${slot.id}',
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

String _vehicleLabel(SlotType type) => switch (type) {
  SlotType.car => 'Car',
  SlotType.motorcycle => 'Motorcycle',
  SlotType.ev => 'Electric vehicle',
  SlotType.accessible => 'Accessible',
  SlotType.vip => 'VIP',
};

String _bayStatus(ParkingSlot slot) {
  if (slot.occupancy == OccupancyStatus.occupied) return 'Occupied';
  if (slot.reservationStatus.name == 'reserved') return 'Reserved';
  return slotCanBeReserved(slot) ? 'Available' : 'Unavailable';
}
