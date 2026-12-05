import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_live_sync.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/simulation/presentation/widgets/live_fleet_map.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities = ref.watch(facilitiesProvider);
    final facility = facilities.valueOrNull
        ?.where((item) => item.isActive)
        .firstOrNull;
    final slots = facility == null
        ? null
        : ref.watch(facilitySlotsProvider(facility.id));
    final bayItems = slots?.valueOrNull;
    final bayError = facilities.hasError || slots?.hasError == true;
    final waitingForBays =
        !facilities.hasValue && facilities.isLoading ||
        slots != null && !slots.hasValue && slots.isLoading;
    final live = ref.watch(supabaseLiveSyncProvider);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final padding = constraints.maxWidth < 590 ? 16.0 : 28.0;
          return ListView(
            padding: EdgeInsets.fromLTRB(padding, padding, padding, 32),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1320),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _OverviewHeader(facilityName: facility?.name, live: live),
                      const SizedBox(height: 23),
                      _SectionHeading(
                        title: 'Bay availability',
                        description:
                            'Current allocation at ${facility?.name ?? 'the active facility'}.',
                      ),
                      const SizedBox(height: 12),
                      if (bayError)
                        _Notice(
                          message: 'Bay availability could not be refreshed.',
                          onRetry: () {
                            ref.invalidate(facilitiesProvider);
                            if (facility != null) {
                              ref.invalidate(
                                facilitySlotsProvider(facility.id),
                              );
                            }
                          },
                        ),
                      if (bayItems?.isNotEmpty == true)
                        _Counts(slots: bayItems!)
                      else if (!bayError && waitingForBays)
                        const LinearProgressIndicator(
                          semanticsLabel: 'Loading bay availability',
                        )
                      else if (!bayError)
                        _Notice(
                          message: facility == null
                              ? 'No active facility is available.'
                              : 'No bays have been published for this facility.',
                        ),
                      const SizedBox(height: 24),
                      if (bayItems?.isNotEmpty == true) ...[
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _SectionHeading(
                                  title: 'Yard preview',
                                  description:
                                      'Vehicle positions shown after gate authorization.',
                                ),
                                const SizedBox(height: 12),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(9),
                                  child: const LiveFleetMap(
                                    staffView: true,
                                    compact: true,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                      const _SectionHeading(
                        title: 'Latest activity',
                        description:
                            'Recent reservations, gate events, and parking sessions.',
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth >= 1050
                              ? 3
                              : constraints.maxWidth >= 710
                              ? 2
                              : 1;
                          return Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              for (final feed in _DashboardFeed.values)
                                SizedBox(
                                  width:
                                      (constraints.maxWidth -
                                          12 * (columns - 1)) /
                                      columns,
                                  child: _RecordList(feed: feed),
                                ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({required this.facilityName, required this.live});

  final String? facilityName;
  final String live;

  @override
  Widget build(BuildContext context) {
    final status = switch (live) {
      'subscribed' => ('Live updates', AdminConsoleTheme.mint),
      'idle' || 'connecting' => ('Connecting…', AdminConsoleTheme.railText),
      _ => ('Live updates offline', AdminConsoleTheme.amber),
    };
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AdminConsoleTheme.ink, Color(0xFF17453F)],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedDefaultTextStyle(
              duration: AdminConsoleTheme.motionOf(context),
              style: TextStyle(
                color: status.$2,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
              child: Text(status.$1),
            ),
            const SizedBox(height: 13),
            Text(
              'Parking operations',
              style: text.headlineLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 5),
            Text(
              facilityName == null
                  ? 'Monitor bay availability and review recent activity.'
                  : 'Monitor bay availability and review recent activity at $facilityName.',
              style: text.bodyMedium?.copyWith(
                color: AdminConsoleTheme.railText,
              ),
            ),
            const SizedBox(height: 17),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AdminConsoleTheme.mint,
                    foregroundColor: AdminConsoleTheme.ink,
                  ),
                  onPressed: () => context.go(RoutePaths.adminLiveParking),
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Open live yard'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    backgroundColor: const Color(0xFF203C48),
                    side: const BorderSide(color: Color(0xFF59757D)),
                  ),
                  onPressed: () => context.go(RoutePaths.adminReservations),
                  icon: const Icon(Icons.event_available_outlined),
                  label: const Text('Reservations'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.description});
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Counts extends StatelessWidget {
  const _Counts({required this.slots});

  final List<ParkingSlot> slots;

  @override
  Widget build(BuildContext context) {
    final occupied = slots
        .where((slot) => slot.occupancy == OccupancyStatus.occupied)
        .length;
    final reserved = slots
        .where(
          (slot) =>
              slot.occupancy != OccupancyStatus.occupied &&
              slot.reservationStatus == SlotStatus.reserved,
        )
        .length;
    final available = slots.where(slotCanBeReserved).length;
    return LayoutBuilder(
      builder: (context, constraints) {
        final scheme = Theme.of(context).colorScheme;
        final entries = [
          (
            'Total bays',
            slots.length,
            Icons.grid_view_outlined,
            scheme.onSurfaceVariant,
          ),
          ('Available', available, Icons.check_circle_outline, scheme.primary),
          (
            'Reserved',
            reserved,
            Icons.event_available_outlined,
            scheme.tertiary,
          ),
          ('Occupied', occupied, Icons.directions_car_outlined, scheme.error),
          (
            'Unavailable',
            slots.length - occupied - reserved - available,
            Icons.block_outlined,
            scheme.onSurfaceVariant,
          ),
        ];
        final columns = constraints.maxWidth >= 880
            ? 5
            : constraints.maxWidth >= 520
            ? 3
            : constraints.maxWidth >= 260
            ? 2
            : 1;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final entry in entries)
              SizedBox(
                width: (constraints.maxWidth - (columns - 1) * 10) / columns,
                child: _Stat(
                  label: entry.$1,
                  value: entry.$2,
                  icon: entry.$3,
                  color: entry.$4,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 19, color: color),
            const SizedBox(height: 8),
            Text(label, style: text.labelLarge),
            AnimatedSwitcher(
              duration: AdminConsoleTheme.motionOf(context),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [...previous, ?current],
              ),
              child: Text(
                '$value',
                key: ValueKey(value),
                style: text.headlineMedium?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum _DashboardFeed {
  reservations(
    'Reservations',
    'bookings',
    'id, reference_code, status, scheduled_arrival_at, created_at',
    'created_at',
    RoutePaths.adminReservations,
    Icons.event_available_outlined,
  ),
  gates(
    'Gate events',
    'gate_events',
    'id, direction, outcome, created_at',
    'created_at',
    RoutePaths.adminGateLogs,
    Icons.sensor_door_outlined,
  ),
  sessions(
    'Parking sessions',
    'parking_sessions',
    'id, phase, started_at, parked_at',
    'started_at',
    RoutePaths.adminParkingSessions,
    Icons.timer_outlined,
  );

  const _DashboardFeed(
    this.title,
    this.table,
    this.columns,
    this.orderBy,
    this.path,
    this.icon,
  );
  final String title;
  final String table;
  final String columns;
  final String orderBy;
  final String path;
  final IconData icon;
}

final _recentDashboardRecords = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, _DashboardFeed>((ref, feed) {
      ref.watch(authSessionControllerProvider.select((auth) => auth.session));
      ref.watch(liveRevisionProvider);
      return staffRows(
        feed.table,
        columns: feed.columns,
        orderBy: feed.orderBy,
        limit: 5,
      );
    });

class _RecordList extends ConsumerWidget {
  const _RecordList({required this.feed});
  final _DashboardFeed feed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = _recentDashboardRecords(feed);
    final records = ref.watch(provider);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(feed.title, style: theme.textTheme.titleMedium),
                TextButton(
                  onPressed: () => context.go(feed.path),
                  child: const Text('View all'),
                ),
              ],
            ),
            const Divider(),
            records.when(
              skipLoadingOnReload: true,
              loading: () => Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: LinearProgressIndicator(
                  semanticsLabel: 'Loading ${feed.title.toLowerCase()}',
                ),
              ),
              error: (_, _) => _Notice(
                message: 'Recent records could not be loaded.',
                onRetry: () => ref.invalidate(provider),
              ),
              data: (rows) => rows.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Text('No records yet.'),
                    )
                  : Column(
                      children: [
                        for (final (index, row) in rows.indexed) ...[
                          if (index > 0) const Divider(),
                          _entry(context, row),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _entry(BuildContext context, Map<String, dynamic> row) {
    final (title, rawStatus, time, detail) = switch (feed) {
      _DashboardFeed.reservations => (
        row['reference_code'] as String? ?? 'Reservation',
        row['status'],
        row['created_at'],
        row['scheduled_arrival_at'] == null
            ? 'No scheduled arrival'
            : 'Arrival: ${_localTime(context, row['scheduled_arrival_at'])}',
      ),
      _DashboardFeed.gates => (
        '${_label(row['direction'])} gate',
        row['outcome'],
        row['created_at'],
        'Gate authorization',
      ),
      _DashboardFeed.sessions => (
        'Parking session',
        row['phase'],
        row['started_at'],
        row['parked_at'] == null
            ? 'No parked time recorded'
            : 'Parked: ${_localTime(context, row['parked_at'])}',
      ),
    };
    final scheme = Theme.of(context).colorScheme;
    final color = switch (rawStatus) {
      'cancelled' || 'denied' || 'expired' => scheme.error,
      'confirmed' || 'authorized' || 'parked' || 'completed' => scheme.primary,
      'pending' || 'arriving' || 'exiting' => scheme.tertiary,
      _ => scheme.onSurfaceVariant,
    };
    return ActivityEntry(
      key: ValueKey(row['id']),
      title: title,
      detail: detail,
      time: _localTime(context, time),
      icon: feed.icon,
      status: _label(rawStatus),
      color: color,
    );
  }
}

String _label(Object? value) {
  final raw = value?.toString().replaceAll('_', ' ').trim() ?? '';
  return raw.isEmpty ? 'Unknown' : '${raw[0].toUpperCase()}${raw.substring(1)}';
}

String _localTime(BuildContext context, Object? raw) {
  final time = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
  if (time == null) return '';
  final local = MaterialLocalizations.of(context);
  return '${local.formatShortDate(time)} · ${local.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';
}

class _Notice extends StatelessWidget {
  const _Notice({required this.message, this.onRetry});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      spacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(message),
        if (onRetry != null)
          TextButton(onPressed: onRetry, child: const Text('Try again')),
      ],
    ),
  );
}
