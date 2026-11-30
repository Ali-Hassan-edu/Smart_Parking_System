import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/network/socket_connection_state.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/core/providers/socket_provider.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/simulation/presentation/painters/parking_lot_painter.dart';
import 'package:smartpark/features/simulation/presentation/widgets/simulation_canvas.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class SimulationDashboardScreen extends ConsumerStatefulWidget {
  const SimulationDashboardScreen({super.key});

  @override
  ConsumerState<SimulationDashboardScreen> createState() =>
      _SimulationDashboardScreenState();
}

class _SimulationDashboardScreenState
    extends ConsumerState<SimulationDashboardScreen> {
  String? _selectedCode;
  final List<String> _log = [];
  String _confirmed = 'empty';
  int _pending = 0;

  Future<void> _send({
    required ParkingSlot slot,
    required String eventType,
    required int count,
    bool? occupied,
  }) async {
    final deviceId = 'sensor-${slot.code.toLowerCase()}';
    for (var index = 0; index < count; index++) {
      final sequence = DateTime.now().microsecondsSinceEpoch + index;
      try {
        final data = await ref
            .read(apiClientProvider)
            .requestData(
              'POST',
              '/api/gateway/events',
              body: {
                'eventId': UuidUtils.eventId(),
                'eventType': eventType,
                'source': 'flutter-simulator',
                'facilityId': slot.facilityId,
                'deviceId': deviceId,
                'timestamp': DateTime.now().toUtc().toIso8601String(),
                'sequence': sequence,
                'schemaVersion': 1,
                'payload': occupied == null ? {} : {'occupied': occupied},
              },
            );
        final body = Map<String, dynamic>.from(data as Map);
        setState(() {
          _confirmed = '${body['confirmedOccupancy'] ?? _confirmed}';
          _pending = body['pendingCount'] is int
              ? body['pendingCount'] as int
              : _pending;
          _log.insert(
            0,
            '${slot.code} $eventType #${index + 1}: confirmed $_confirmed, pending $_pending, changed ${body['changed']}',
          );
        });
      } on ApiException catch (error) {
        setState(
          () => _log.insert(0, '${slot.code} rejected: ${error.message}'),
        );
      }
    }
    ref.read(liveRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilitiesProvider);
    final connection = ref.watch(liveConnectionProvider);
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
    final facilityId = facility?.id ?? '';
    if (facilityId.isNotEmpty) {
      ref.read(socketServiceProvider).joinFacility(facilityId);
    }
    final slots = ref.watch(facilitySlotsProvider(facilityId));
    final slotItems = slots.maybeWhen(
      data: (items) => items,
      orElse: () => <ParkingSlot>[],
    );
    ParkingSlot? selected;
    for (final slot in slotItems) {
      if (slot.code == _selectedCode) {
        selected = slot;
      }
    }
    final available = slotItems
        .where(
          (slot) =>
              slot.occupancy == OccupancyStatus.empty &&
              slot.operationalAvailability == 'available',
        )
        .length;
    return Scaffold(
      appBar: AppBar(title: const Text('Simulation')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(
            connection == SocketConnectionState.connected
                ? 'Connected'
                : 'Not connected',
            style: TextStyle(
              color: connection == SocketConnectionState.connected
                  ? AppColors.available
                  : AppColors.occupied,
            ),
          ),
          Text('Available bays: $available of ${slotItems.length}'),
          Text(
            'Last confirmed occupancy: $_confirmed. Pending readings: $_pending',
          ),
          const SizedBox(height: AppSpacing.md),
          SimulationCanvas(
            bays: [
              for (final slot in slotItems)
                BayMark(
                  code: slot.code,
                  x: slot.x,
                  y: slot.y,
                  width: slot.width == 0 ? 80 : slot.width,
                  height: slot.height == 0 ? 48 : slot.height,
                  occupied: slot.occupancy == OccupancyStatus.occupied,
                  sensorHealthy:
                      slot.sensorHealth == SensorHealthStatus.healthy,
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final slot in slotItems)
                ChoiceChip(
                  label: Text(slot.code),
                  selected: slot.code == _selectedCode,
                  onSelected: (_) => setState(() => _selectedCode = slot.code),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: 'Occupied reading',
            onPressed: selected == null
                ? null
                : () => _send(
                    slot: selected!,
                    eventType: 'sensor.reading',
                    count: 1,
                    occupied: true,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Empty reading',
            onPressed: selected == null
                ? null
                : () => _send(
                    slot: selected!,
                    eventType: 'sensor.reading',
                    count: 1,
                    occupied: false,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'False reading',
            onPressed: selected == null
                ? null
                : () => _send(
                    slot: selected!,
                    eventType: 'sensor.reading',
                    count: 1,
                    occupied: selected.occupancy != OccupancyStatus.occupied,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Three consecutive occupied readings',
            onPressed: selected == null
                ? null
                : () => _send(
                    slot: selected!,
                    eventType: 'sensor.reading',
                    count: 3,
                    occupied: true,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Sensor heartbeat',
            onPressed: selected == null
                ? null
                : () => _send(
                    slot: selected!,
                    eventType: 'sensor.heartbeat',
                    count: 1,
                  ),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: 'Reset local view',
            onPressed: () => setState(() {
              _selectedCode = null;
              _log.clear();
              _confirmed = 'empty';
              _pending = 0;
            }),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Event log'),
          for (final line in _log.take(12)) Text(line),
        ],
      ),
    );
  }
}
