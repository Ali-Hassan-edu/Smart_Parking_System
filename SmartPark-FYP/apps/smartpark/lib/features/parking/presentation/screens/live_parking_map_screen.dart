import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class LiveParkingMapScreen extends ConsumerStatefulWidget {
  const LiveParkingMapScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  ConsumerState<LiveParkingMapScreen> createState() => _LiveParkingMapScreenState();
}

class _LiveParkingMapScreenState extends ConsumerState<LiveParkingMapScreen> {
  String? _selectedId;
  String _filter = 'all';
  final _transform = TransformationController();

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _zoom(double factor) {
    final next = Matrix4.copy(_transform.value)..scaleByDouble(factor, factor, 1, 1);
    _transform.value = next;
  }

  @override
  Widget build(BuildContext context) {
    final slots = ref.watch(facilitySlotsProvider(widget.facilityId ?? ''));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Live parking')),
      body: slots.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) {
          final available = items.where(slotCanBeReserved).length;
          final occupied = items.where((slot) => slot.occupancy == OccupancyStatus.occupied).length;
          final reserved = items.where((slot) => slot.reservationStatus.name == 'reserved').length;
          final visible = items.where((slot) {
            if (_filter == 'car') {
              return slot.type == SlotType.car || slot.type == SlotType.ev;
            }
            if (_filter == 'motorcycle') {
              return slot.type == SlotType.motorcycle;
            }
            return true;
          }).toList();
          ParkingSlot? selected;
          for (final slot in items) {
            if (slot.id == _selectedId) {
              selected = slot;
            }
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  _Count(color: AppColors.available, label: 'Available $available'),
                  _Count(color: AppColors.reserved, label: 'Reserved $reserved'),
                  _Count(color: AppColors.occupied, label: 'Occupied $occupied'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(label: Text('All (${items.length})'), selected: _filter == 'all', onSelected: (_) => setState(() => _filter = 'all')),
                  ChoiceChip(label: const Text('Car'), selected: _filter == 'car', onSelected: (_) => setState(() => _filter = 'car')),
                  ChoiceChip(label: const Text('Motorcycle'), selected: _filter == 'motorcycle', onSelected: (_) => setState(() => _filter = 'motorcycle')),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Ground floor. Pinch or use the controls to zoom.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(tooltip: 'Zoom out', onPressed: () => _zoom(0.85), icon: const Icon(Icons.remove)),
                  IconButton(tooltip: 'Zoom in', onPressed: () => _zoom(1.15), icon: const Icon(Icons.add)),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 280,
                  child: InteractiveViewer(
                    transformationController: _transform,
                    minScale: 0.8,
                    maxScale: 2.4,
                    boundaryMargin: const EdgeInsets.all(48),
                    child: ParkingBayBoard(
                      slots: visible,
                      selectedId: _selectedId,
                      onSelected: (slot) => setState(() => _selectedId = slot.id),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              const Wrap(
                spacing: AppSpacing.sm,
                children: [
                  _Count(color: AppColors.available, label: 'Available'),
                  _Count(color: AppColors.reserved, label: 'Reserved'),
                  _Count(color: AppColors.occupied, label: 'Occupied'),
                  _Count(color: AppColors.offline, label: 'Out of service'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (selected == null)
                const Text('Select a bay to reserve it or see why it is unavailable.')
              else
                _Selection(slot: selected),
            ],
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
    return Chip(
      avatar: CircleAvatar(backgroundColor: color, radius: 6),
      label: Text(label),
      backgroundColor: AppColors.surface,
    );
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
    if (oldWidget.slot.id != widget.slot.id || oldWidget.slot.type != widget.slot.type) {
      _rate = _loadRate();
    }
  }

  Future<String> _loadRate() {
    final slot = widget.slot;
    final vehicleClass = slot.type == SlotType.motorcycle ? 'motorcycle' : 'car';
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
        return 'No enabled $vehicleClass rate is published. The server quote is the amount charged.';
      }
      final row = rows.first;
      final first = ((row['first_hour_minor'] as num?) ?? 0) / 100;
      final next = ((row['next_hour_minor'] as num?) ?? 0) / 100;
      return 'Published $vehicleClass rate: PKR ${first.toStringAsFixed(0)} first hour, then PKR ${next.toStringAsFixed(0)}. The reservation quote is the amount charged.';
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
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(slot.code, style: Theme.of(context).textTheme.headlineSmall),
          Text(occupied ? 'This bay is occupied and cannot be reserved.' : reservable ? 'Available for a new reservation. The hold lasts 15 minutes after arrival.' : 'This bay is reserved or out of service.'),
          const SizedBox(height: AppSpacing.sm),
          Text('${slot.type.name} · sensor ${slot.sensorHealth.name}'),
          const SizedBox(height: AppSpacing.sm),
          FutureBuilder<String>(
            future: _rate,
            builder: (context, snapshot) => Text(snapshot.data ?? 'Loading the published rate.'),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: reservable ? 'Reserve slot' : 'Not available',
            onPressed: reservable
                ? () => context.go('${RoutePaths.createBooking}?facilityId=${slot.facilityId}&slotId=${slot.id}')
                : null,
          ),
        ],
      ),
    );
  }
}
