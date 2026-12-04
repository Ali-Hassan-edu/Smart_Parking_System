import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_live_sync.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/simulation/presentation/widgets/live_fleet_map.dart';
import 'package:smartpark/features/simulation/presentation/widgets/simulation_stage.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

/// Full-page yard for staff. The map is the page, not a small card.
class YardWorkspace extends ConsumerStatefulWidget {
  const YardWorkspace({super.key});

  @override
  ConsumerState<YardWorkspace> createState() => _YardWorkspaceState();
}

class _YardWorkspaceState extends ConsumerState<YardWorkspace> {
  late Future<_YardLists> _lists;

  @override
  void initState() {
    super.initState();
    _lists = _load();
  }

  Future<_YardLists> _load() async {
    try {
      final waiting = await staffRows(
        'bookings',
        columns: 'id, reference_code, status, slot_id, parking_slots(code)',
        orderBy: 'scheduled_arrival_at',
        limit: 20,
        equals: const {'status': 'confirmed'},
      );
      final events = await staffRows(
        'gate_events',
        columns: 'id, direction, outcome, created_at',
        orderBy: 'created_at',
        limit: 8,
      );
      return _YardLists(waiting: waiting, events: events);
    } on ApiException catch (error) {
      return _YardLists(waiting: const [], events: const [], error: error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(liveRevisionProvider, (previous, next) {
      setState(() => _lists = _load());
    });
    final live = ref.watch(supabaseLiveSyncProvider);
    final role = ref.watch(authSessionControllerProvider).session?.role;
    final facility = ref.watch(facilitiesProvider).valueOrNull?.where((item) => item.isActive).firstOrNull;
    final slots = facility == null
        ? const <ParkingSlot>[]
        : ref.watch(facilitySlotsProvider(facility.id)).valueOrNull ?? const <ParkingSlot>[];
    final sessions = ref.watch(liveSessionsProvider).valueOrNull ?? const <Map<String, dynamic>>[];
    final reserved = slots.where((slot) => slot.reservationStatus.name == 'reserved').length;
    final occupied = slots.where((slot) => slot.occupancy == OccupancyStatus.occupied).length;
    final incoming = sessions.where((row) => row['phase'] == 'arriving').length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(facility?.name ?? 'Parking yard', overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                live == 'subscribed' ? 'Live' : 'Connecting',
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.accent),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Stat(label: 'Total', value: '${slots.length}', color: AppColors.primary),
                _Stat(label: 'Free', value: '${slots.length - occupied}', color: AppColors.available),
                _Stat(label: 'Reserved', value: '$reserved', color: AppColors.reserved),
                _Stat(label: 'Occupied', value: '$occupied', color: AppColors.occupied),
                _Stat(label: 'Incoming', value: '$incoming', color: AppColors.accent),
              ],
            ),
          ),
          if (role == UserRole.operator)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                children: [
                  TextButton(onPressed: () => context.go(RoutePaths.operatorDashboard), child: const Text('Authorize')),
                  TextButton(onPressed: () => context.go(RoutePaths.operatorVerifyTicket), child: const Text('Check a pass')),
                  TextButton(onPressed: () => context.go(RoutePaths.operatorWalkInRegistration), child: const Text('Manual entry')),
                ],
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: SimulationStage(slots: slots),
            ),
          ),
          SizedBox(height: 112, child: _Events(lists: _lists)),
        ],
      ),
    );
  }
}

class _Events extends StatelessWidget {
  const _Events({required this.lists});

  final Future<_YardLists> lists;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: FutureBuilder<_YardLists>(
        future: lists,
        builder: (context, snapshot) {
          final events = snapshot.data?.events ?? const <Map<String, dynamic>>[];
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            scrollDirection: Axis.horizontal,
            children: [
              const Center(child: Text('Recent gate events', style: TextStyle(fontWeight: FontWeight.w800))),
              const SizedBox(width: 16),
              if (events.isEmpty) const Center(child: Text('None yet')),
              for (final row in events)
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Center(
                    child: Text('${DateTimeUtils.words('${row['direction']}')} · ${DateTimeUtils.words('${row['outcome']}')}'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.color});

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text('$label  $value', style: TextStyle(fontWeight: FontWeight.w800, color: color)),
    );
  }
}

class _YardLists {
  const _YardLists({required this.waiting, required this.events, this.error});

  final List<Map<String, dynamic>> waiting;
  final List<Map<String, dynamic>> events;
  final String? error;
}
