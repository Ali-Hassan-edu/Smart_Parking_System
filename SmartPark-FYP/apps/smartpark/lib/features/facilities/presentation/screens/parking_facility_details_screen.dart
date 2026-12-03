import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingFacilityDetailsScreen extends ConsumerWidget {
  const ParkingFacilityDetailsScreen({this.facilityId, super.key});

  final String? facilityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = facilityId ?? '';
    final facilities = ref.watch(facilitiesProvider);
    final slots = ref.watch(facilitySlotsProvider(id));
    final facility = facilities.maybeWhen(
      data: (items) {
        for (final item in items) {
          if (item.id == id) {
            return item;
          }
        }
        return null;
      },
      orElse: () => null,
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: Text(facility?.name ?? 'Facility details')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset(
              'assets/images/facilities/smartpark_central.png',
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(facility?.address ?? ''),
          const SizedBox(height: AppSpacing.sm),
          if (id.isNotEmpty) _FacilityFacts(facilityId: id),
          const SizedBox(height: AppSpacing.sm),
          slots.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(error.toString()),
            data: (items) {
              final occupied = items.where((slot) => slot.occupancy == OccupancyStatus.occupied).length;
              final reserved = items.where((slot) => slot.reservationStatus.name == 'reserved').length;
              final available = items.length - occupied - reserved;
              final full = items.isNotEmpty && available <= 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    full ? 'Facility full' : '$available of ${items.length} spaces free',
                    style: TextStyle(
                      color: full ? AppColors.occupied : AppColors.available,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      minHeight: 8,
                      value: items.isEmpty ? 0 : occupied / items.length,
                      color: AppColors.occupied,
                      backgroundColor: AppColors.available.withValues(alpha: 0.25),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('$occupied occupied · $reserved reserved · $available free'),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.lg),
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('How a visit works', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: AppSpacing.sm),
                Text('1. Reserve a free bay. The hold lasts 15 minutes after the arrival time.'),
                Text('2. Show the digital gate pass at entry.'),
                Text('3. Pay the quoted fee from the demo wallet before exit.'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Floor map and slots',
            onPressed: id.isEmpty
                ? null
                : () => context.go(
                    RoutePaths.liveParkingMap.replaceFirst(':facilityId', id),
                  ),
          ),
        ],
      ),
    );
  }
}

class _FacilityFacts extends StatefulWidget {
  const _FacilityFacts({required this.facilityId});

  final String facilityId;

  @override
  State<_FacilityFacts> createState() => _FacilityFactsState();
}

class _FacilityFactsState extends State<_FacilityFacts> {
  late Future<_Facts> _future = _load();

  @override
  void didUpdateWidget(covariant _FacilityFacts oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.facilityId != widget.facilityId) {
      _future = _load();
    }
  }

  Future<_Facts> _load() {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final facility = await client
          .from('facilities')
          .select('opens_at, closes_at, timezone')
          .eq('id', widget.facilityId)
          .maybeSingle();
      final rates = await client
          .from('pricing_rules')
          .select('vehicle_class, first_hour_minor, next_hour_minor')
          .eq('facility_id', widget.facilityId)
          .eq('enabled', true);
      return _Facts(
        hours: facility == null
            ? 'Hours are not published.'
            : 'Open ${facility['opens_at']}–${facility['closes_at']} (${facility['timezone']})',
        rates: [
          for (final row in rates)
            '${row['vehicle_class']}: PKR ${((row['first_hour_minor'] as num?) ?? 0) / 100} first hour, then PKR ${((row['next_hour_minor'] as num?) ?? 0) / 100}',
        ],
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_Facts>(
      future: _future,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox(height: 8, child: LinearProgressIndicator());
        }
        final facts = snapshot.data!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(facts.hours),
            for (final rate in facts.rates) Text(rate),
            if (facts.rates.isEmpty) const Text('No enabled rate is published for this facility.'),
          ],
        );
      },
    );
  }
}

class _Facts {
  const _Facts({required this.hours, required this.rates});

  final String hours;
  final List<String> rates;
}
