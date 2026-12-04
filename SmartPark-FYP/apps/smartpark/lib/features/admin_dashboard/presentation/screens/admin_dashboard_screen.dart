import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/simulation/presentation/widgets/live_fleet_map.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_logo.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final facilities = ref.watch(facilitiesProvider);
    final facility = facilities.maybeWhen(
      data: (items) {
        for (final item in items) {
          if (item.name == 'SmartPark Central') {
            return item;
          }
        }
        return items.isEmpty ? null : items.first;
      },
      orElse: () => null,
    );
    final slots = ref.watch(facilitySlotsProvider(facility?.id ?? ''));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          onPressed: () => ShellMenu.openOf(context, fallback: openAdminMenu),
          icon: const Icon(Icons.menu),
        ),
        title: const SmartParkLogo(compact: true),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authSessionControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go(RoutePaths.adminLogin);
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(
            facility?.name ?? 'Administrator',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.md),
          slots.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(error.toString()),
            data: (items) => _Counts(slots: items),
          ),
          const SizedBox(height: AppSpacing.lg),
          const LiveFleetMap(staffView: true),
          const SizedBox(height: AppSpacing.lg),
          const Text('Records', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final link in const [
                ('Reservations', RoutePaths.adminReservations),
                ('Sessions', RoutePaths.adminParkingSessions),
                ('Gate logs', RoutePaths.adminGateLogs),
                ('Alerts', RoutePaths.adminAlerts),
                ('Transactions', RoutePaths.adminTransactions),
                ('Audit log', RoutePaths.adminAuditLogs),
                ('Users', RoutePaths.adminUsers),
                ('Live map', RoutePaths.adminLiveParking),
                ('Simulation', RoutePaths.simulationDashboard),
              ])
                ActionChip(
                  label: Text(link.$1),
                  onPressed: () => context.go(link.$2),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const _RecordList(
            title: 'Latest reservations',
            table: 'bookings',
            columns: 'id, reference_code, status, scheduled_arrival_at, created_at',
            orderBy: 'created_at',
            line: _bookingLine,
          ),
          const _RecordList(
            title: 'Latest gate events',
            table: 'gate_events',
            columns: 'id, direction, outcome, created_at',
            orderBy: 'created_at',
            line: _gateLine,
          ),
          const _RecordList(
            title: 'Latest sessions',
            table: 'parking_sessions',
            columns: 'id, phase, started_at, parked_at',
            orderBy: 'started_at',
            line: _sessionLine,
          ),
        ],
      ),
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
        .where((slot) => slot.reservationStatus.name == 'reserved')
        .length;
    final available = slots.length - occupied - reserved;
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _Stat(label: 'Total', value: '${slots.length}'),
        _Stat(label: 'Available', value: '$available'),
        _Stat(label: 'Reserved', value: '$reserved'),
        _Stat(label: 'Occupied', value: '$occupied'),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 140,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          Text(value, style: Theme.of(context).textTheme.headlineSmall),
        ],
      ),
    );
  }
}

String _bookingLine(Map<String, dynamic> row) => '${row['reference_code']} · ${row['status']} · ${row['scheduled_arrival_at']}';

String _gateLine(Map<String, dynamic> row) => '${row['direction']} · ${row['outcome']} · ${row['created_at']}';

String _sessionLine(Map<String, dynamic> row) => '${row['phase']} · started ${row['started_at']}';

class _RecordList extends StatelessWidget {
  const _RecordList({
    required this.title,
    required this.table,
    required this.columns,
    required this.orderBy,
    required this.line,
  });

  final String title;
  final String table;
  final String columns;
  final String orderBy;
  final String Function(Map<String, dynamic> row) line;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: staffRows(table, columns: columns, orderBy: orderBy, limit: 8),
      builder: (context, snapshot) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              if (snapshot.connectionState != ConnectionState.done)
                const LinearProgressIndicator()
              else if (snapshot.hasError)
                Text('${snapshot.error}', style: const TextStyle(color: AppColors.occupied))
              else if (snapshot.data == null || snapshot.data!.isEmpty)
                const Text('No records yet.')
              else
                for (final row in snapshot.data!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(line(row), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ),
            ],
          ),
        );
      },
    );
  }
}
