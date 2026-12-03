import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_filter_sheet.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class ParkingDiscoveryScreen extends ConsumerStatefulWidget {
  const ParkingDiscoveryScreen({super.key});

  @override
  ConsumerState<ParkingDiscoveryScreen> createState() => _ParkingDiscoveryScreenState();
}

class _ParkingDiscoveryScreenState extends ConsumerState<ParkingDiscoveryScreen> {
  String _filter = 'all';
  var _onlyAvailable = false;
  final _search = TextEditingController();
  var _appliedQuery = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_appliedQuery) {
      return;
    }
    _appliedQuery = true;
    final type = GoRouterState.of(context).uri.queryParameters['type'];
    if (type == 'car' || type == 'motorcycle') {
      _filter = type!;
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilitiesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const DriverMenuButton(), title: const Text('Find parking')),
      body: facilities.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) {
          final query = _search.text.trim().toLowerCase();
          final visible = items.where((facility) {
            if (!facility.isActive) {
              return false;
            }
            if (query.isEmpty) {
              return true;
            }
            return facility.name.toLowerCase().contains(query) || facility.address.toLowerCase().contains(query);
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Search facility',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filledTonal(
                    tooltip: 'Filters',
                    onPressed: () async {
                      final result = await showModalBottomSheet<ParkingSearchFilters>(
                        context: context,
                        showDragHandle: true,
                        builder: (context) => ParkingFilterSheet(
                          initial: ParkingSearchFilters(type: _filter, onlyAvailable: _onlyAvailable),
                        ),
                      );
                      if (result != null) {
                        setState(() {
                          _filter = result.type;
                          _onlyAvailable = result.onlyAvailable;
                        });
                      }
                    },
                    icon: const Icon(Icons.tune),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  ChoiceChip(label: const Text('All spaces'), selected: _filter == 'all', onSelected: (_) => setState(() => _filter = 'all')),
                  ChoiceChip(label: const Text('Car'), selected: _filter == 'car', onSelected: (_) => setState(() => _filter = 'car')),
                  ChoiceChip(label: const Text('Motorcycle'), selected: _filter == 'motorcycle', onSelected: (_) => setState(() => _filter = 'motorcycle')),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (visible.isEmpty) const Text('No facilities match that search.'),
              for (final facility in visible)
                _FacilityCard(facility: facility, filter: _filter, onlyAvailable: _onlyAvailable),
            ],
          );
        },
      ),
    );
  }
}

class _FacilityCard extends ConsumerWidget {
  const _FacilityCard({required this.facility, required this.filter, required this.onlyAvailable});

  final ParkingFacility facility;
  final String filter;
  final bool onlyAvailable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(facilitySlotsProvider(facility.id));
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: slots.when(
        loading: () => const LinearProgressIndicator(),
        error: (error, _) => Text(error.toString()),
        data: (items) {
          final matching = items.where((slot) {
            if (filter == 'car') {
              return slot.type == SlotType.car || slot.type == SlotType.ev;
            }
            if (filter == 'motorcycle') {
              return slot.type == SlotType.motorcycle;
            }
            return true;
          }).toList();
          final free = matching.where(slotCanBeReserved).length;
          final full = matching.isNotEmpty && free == 0;
          if (onlyAvailable && free == 0) {
            return const SizedBox.shrink();
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(facility.name, style: Theme.of(context).textTheme.titleMedium),
              Text(facility.address),
              const SizedBox(height: AppSpacing.sm),
              Text(
                full ? 'Currently full' : '$free / ${matching.length} available',
                style: TextStyle(
                  color: full ? AppColors.occupied : AppColors.available,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: full ? 'View full facility' : 'View details',
                onPressed: () => context.go(
                  RoutePaths.parkingFacilityDetails.replaceFirst(':facilityId', facility.id),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
