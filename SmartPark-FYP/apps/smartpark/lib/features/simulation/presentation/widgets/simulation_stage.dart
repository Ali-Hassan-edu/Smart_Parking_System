import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/simulation/domain/simulation_engine.dart';
import 'package:smartpark/features/simulation/presentation/painters/simulation_painter.dart';

/// Operator yard. Vehicles come from the server: a driver who presented a QR pass at the
/// entry gate waits here until the operator approves or rejects. The animation drives each
/// approved vehicle to its bay, the bay sensor confirms parking, and paid sessions drive out.
class SimulationStage extends ConsumerStatefulWidget {
  const SimulationStage({required this.slots, super.key});

  final List<ParkingSlot> slots;

  @override
  ConsumerState<SimulationStage> createState() => _SimulationStageState();
}

class _SimulationStageState extends ConsumerState<SimulationStage> with SingleTickerProviderStateMixin {
  static const _denials = {'TICKET_EXPIRED', 'TICKET_ALREADY_USED', 'BOOKING_NOT_FOUND', 'NOT_AT_GATE'};
  static const _rejectReasons = ['Plate does not match the pass', 'Vehicle refused by the operator'];

  final _engine = SimulationEngine();
  final _busy = <String>{};
  final _requestIds = <String, String>{};
  final _testIds = <String>{};
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  bool _autoApprove = false;
  bool _loading = false;
  bool _reloadAgain = false;
  String? _selectedId;
  String? _slotChoice;
  String? _notice;

  @override
  void initState() {
    super.initState();
    _engine.awaitServer = true;
    _engine.offers = _offers();
    _engine.start();
    _ticker = createTicker(_onTick)..start();
    Future<void>.microtask(_loadQueue);
  }

  @override
  void didUpdateWidget(SimulationStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An empty list means the slots are reloading; keep the bays the yard already knows.
    if (!identical(oldWidget.slots, widget.slots) && widget.slots.isNotEmpty) {
      _engine.offers = _offers();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final raw = (elapsed - _last).inMicroseconds / 1000000;
    _last = elapsed;
    if (raw <= 0) {
      return;
    }
    // A throttled browser tab delivers slow frames; cap the step so vehicles keep moving without jumping.
    final dt = raw > 0.1 ? 0.1 : raw;
    _engine.tick(dt);
    _confirmArrivals();
    _finishDepartures();
    _autoApproveFront();
    if (mounted) {
      setState(() {});
    }
  }

  SimVehicle? get _front {
    final waiting = _engine.vehicles.where((item) => item.motion == SimMotion.verifying && !item.serverAccepted).toList()
      ..sort((a, b) => a.queueIndex.compareTo(b.queueIndex));
    return waiting.firstOrNull;
  }

  void _autoApproveFront() {
    final front = _front;
    if (!_autoApprove || front == null || _busy.contains(front.id)) {
      return;
    }
    _approve(front);
  }

  Future<void> _approve(SimVehicle vehicle) async {
    final bookingId = vehicle.bookingId;
    if (bookingId == null || _busy.contains(vehicle.id)) {
      return;
    }
    setState(() => _busy.add(vehicle.id));
    try {
      final result = await ref.read(parkingLifecycleApiProvider).staffOpenEntry(bookingId);
      _engine.acceptFromServer(vehicle.id, vehicle.slotCode ?? '', '${result['sessionId'] ?? ''}');
      _requestIds.remove(vehicle.id);
      _say('Entry approved for ${vehicle.plate}.');
    } on ApiException catch (error) {
      final code = error.code;
      if (code != null && _denials.contains(code)) {
        try {
          await const StaffOperations().noteEntryDenial(bookingId: bookingId, reason: code);
        } on ApiException {
          // The refusal is still shown on the vehicle.
        }
        _engine.rejectFromServer(vehicle.id, error.message);
      }
      _say(error.message);
    } finally {
      _busy.remove(vehicle.id);
      ref.read(liveRevisionProvider.notifier).bump();
    }
  }

  Future<void> _reject(SimVehicle vehicle, String reason) async {
    final requestId = _requestIds[vehicle.id];
    if (requestId == null || _busy.contains(vehicle.id)) {
      return;
    }
    setState(() => _busy.add(vehicle.id));
    try {
      await const StaffOperations().rejectEntry(requestId: requestId, reason: reason);
      _requestIds.remove(vehicle.id);
      _engine.rejectFromServer(vehicle.id, reason);
      _say('Entry refused for ${vehicle.plate}: $reason');
    } on ApiException catch (error) {
      _say(error.message);
    } finally {
      _busy.remove(vehicle.id);
      ref.read(liveRevisionProvider.notifier).bump();
    }
  }

  void _confirmArrivals() {
    for (final vehicle in _engine.vehicles) {
      final sessionId = vehicle.sessionId;
      if (vehicle.motion != SimMotion.parked || vehicle.parkRecorded || sessionId == null || sessionId.isEmpty) {
        continue;
      }
      vehicle.parkRecorded = true;
      final slot = widget.slots.where((item) => item.code == vehicle.slotCode).firstOrNull;
      if (slot != null) {
        _recordPark(slot, sessionId);
      }
    }
  }

  Future<bool> _sensor(ParkingSlot slot, String occupancy) async {
    final base = DateTime.now().microsecondsSinceEpoch;
    for (var index = 0; index < 3; index++) {
      try {
        await SupabaseGateway.guard(() {
          return SupabaseGateway.requireClient().rpc(
            'process_sensor_event',
            params: {
              'p_event_id': UuidUtils.eventId(),
              'p_event_type': 'reading',
              'p_source': 'operator-yard',
              'p_facility_id': slot.facilityId,
              'p_device_id': 'sensor-${slot.code.toLowerCase()}',
              'p_timestamp': DateTime.now().toUtc().toIso8601String(),
              'p_sequence': base + index + 1,
              'p_schema_version': 1,
              'p_payload': {'occupancy': occupancy},
            },
          );
        });
      } on ApiException catch (error) {
        _say(error.message);
        return false;
      }
    }
    return true;
  }

  Future<void> _recordPark(ParkingSlot slot, String sessionId) async {
    if (!await _sensor(slot, 'occupied')) {
      return;
    }
    try {
      await ref.read(parkingLifecycleApiProvider).confirmParked(sessionId);
    } on ApiException catch (error) {
      _say(error.message);
    }
    ref.read(liveRevisionProvider.notifier).bump();
  }

  void _finishDepartures() {
    for (final vehicle in _engine.vehicles) {
      final sessionId = vehicle.sessionId;
      if (!vehicle.bayCleared || vehicle.exitRecorded || sessionId == null || sessionId.isEmpty) {
        continue;
      }
      vehicle.exitRecorded = true;
      final slot = widget.slots.where((item) => item.code == vehicle.slotCode).firstOrNull;
      if (slot != null) {
        _recordExit(slot, sessionId, vehicle.plate);
      }
    }
  }

  Future<void> _recordExit(ParkingSlot slot, String sessionId, String plate) async {
    if (!await _sensor(slot, 'empty')) {
      return;
    }
    try {
      await ref.read(parkingLifecycleApiProvider).complete(sessionId);
      _say('$plate left ${slot.code}. The bay is free and the receipt is issued.');
    } on ApiException catch (error) {
      _say(error.message);
    }
    ref.read(liveRevisionProvider.notifier).bump();
  }

  Future<void> _loadQueue() async {
    if (_loading) {
      _reloadAgain = true;
      return;
    }
    _loading = true;
    try {
      final client = SupabaseGateway.requireClient();
      final facilityId = widget.slots.firstOrNull?.facilityId;
      var requestQuery = client
          .from('entry_requests')
          .select('id, booking_id, is_test, bookings(reference_code, vehicles(registration_number, vehicle_type), parking_slots(code))')
          .eq('status', 'waiting');
      var sessionQuery = client
          .from('parking_sessions')
          .select('id, phase, booking_id, parking_slots(code), bookings(reference_code, is_test, vehicles(registration_number, vehicle_type))')
          .neq('phase', 'completed');
      if (facilityId != null && facilityId.isNotEmpty) {
        requestQuery = requestQuery.eq('facility_id', facilityId);
        sessionQuery = sessionQuery.eq('facility_id', facilityId);
      }
      final requests = [for (final row in await requestQuery.order('requested_at').limit(40) as List) Map<String, dynamic>.from(row as Map)];
      final sessions = [for (final row in await sessionQuery.order('created_at').limit(80) as List) Map<String, dynamic>.from(row as Map)];

      // Vehicles the gate already approved go first, so they are never stuck behind ones still waiting.
      final withSession = <String>{};
      for (final row in sessions) {
        final id = '${row['booking_id']}';
        final booking = _asMap(row['bookings']);
        final vehicle = _asMap(booking?['vehicles']);
        final plate = '${vehicle?['registration_number'] ?? booking?['reference_code'] ?? id}';
        final bike = vehicle?['vehicle_type'] == 'motorcycle';
        final code = '${_asMap(row['parking_slots'])?['code'] ?? ''}';
        final sessionId = '${row['id']}';
        withSession.add(id);
        if (booking?['is_test'] == true) {
          _testIds.add(id);
        }
        switch (row['phase']) {
          case 'arriving':
            _engine.ensureQueued(id: id, plate: plate, driverId: id, bookingId: id, bike: bike, slotCode: code);
            final existing = _engine.vehicles.where((item) => item.id == id).firstOrNull;
            if (existing != null && !existing.serverAccepted) {
              _engine.acceptFromServer(id, code, sessionId);
            }
          case 'parked':
            _engine.placeParked(id: id, plate: plate, driverId: id, bike: bike, slotCode: code, sessionId: sessionId, bookingId: id);
          case 'exiting':
            _engine.placeParked(id: id, plate: plate, driverId: id, bike: bike, slotCode: code, sessionId: sessionId, bookingId: id);
            _engine.beginExit(id);
        }
      }

      final waiting = <String>{};
      for (final row in requests) {
        final id = '${row['booking_id']}';
        final booking = _asMap(row['bookings']);
        final vehicle = _asMap(booking?['vehicles']);
        waiting.add(id);
        _requestIds[id] = '${row['id']}';
        if (row['is_test'] == true) {
          _testIds.add(id);
        }
        _engine.ensureQueued(
          id: id,
          plate: '${vehicle?['registration_number'] ?? booking?['reference_code'] ?? id}',
          driverId: id,
          bookingId: id,
          bike: vehicle?['vehicle_type'] == 'motorcycle',
          slotCode: _asMap(booking?['parking_slots'])?['code']?.toString(),
        );
      }

      // A vehicle that is no longer waiting (cancelled, expired, or refused from another screen) leaves the queue.
      for (final vehicle in _engine.vehicles.toList()) {
        final queued = vehicle.motion == SimMotion.queued || vehicle.motion == SimMotion.verifying;
        if (queued && !vehicle.serverAccepted && !waiting.contains(vehicle.id) && !withSession.contains(vehicle.id) && !_busy.contains(vehicle.id)) {
          _engine.rejectFromServer(vehicle.id, 'No longer waiting at the gate');
        }
      }
      if (mounted) {
        setState(() {});
      }
    } on ApiException catch (error) {
      _say(error.message);
    } catch (_) {
      _say('The gate queue could not be loaded.');
    } finally {
      _loading = false;
      if (_reloadAgain) {
        _reloadAgain = false;
        Future<void>.microtask(_loadQueue);
      }
    }
  }

  Map<String, dynamic>? _asMap(Object? value) => value is Map ? Map<String, dynamic>.from(value) : null;

  Future<void> _prepare(int count) async {
    _say('Creating $count test vehicles at the entry gate.');
    try {
      await const StaffOperations().prepareGateFixture(count: count);
      await _loadQueue();
      _say('$count test vehicles are waiting at the gate. Approve them, or switch on auto-approve.');
    } on ApiException catch (error) {
      _say(error.message);
    }
  }

  Future<void> _clearTestVehicles() async {
    try {
      await const StaffOperations().clearGateFixture();
      for (final id in _testIds) {
        _engine.remove(id);
        _requestIds.remove(id);
      }
      _testIds.clear();
      await _loadQueue();
      _say('Test vehicles and their records were removed. Customer bookings were not changed.');
    } on ApiException catch (error) {
      _say(error.message);
    }
  }

  Future<void> _exitSelected(SimVehicle vehicle) async {
    final sessionId = vehicle.sessionId;
    if (sessionId == null || sessionId.isEmpty) {
      _say('This vehicle has no server session yet.');
      return;
    }
    final api = ref.read(parkingLifecycleApiProvider);
    try {
      await api.staffCollectDemoFee(sessionId);
      await api.authorizeExit(sessionId);
      _engine.beginExit(vehicle.id);
      _say('${vehicle.plate} is leaving. The bay is released when its sensor reads empty.');
    } on ApiException catch (error) {
      _say(error.message);
    }
  }

  void _say(String message) {
    if (mounted) {
      setState(() => _notice = message);
    }
  }

  List<BayOffer> _offers() {
    return [
      for (final slot in widget.slots)
        BayOffer(
          code: slot.code,
          stored: Rect.fromLTWH(
            slot.x == 0 ? 40 : slot.x,
            slot.y == 0 ? 40 : slot.y,
            slot.width == 0 ? 80 : slot.width,
            slot.height == 0 ? 48 : slot.height,
          ),
          bike: slot.type == SlotType.motorcycle,
          reserved: slot.reservationStatus == SlotStatus.reserved,
          occupied: slot.occupancy == OccupancyStatus.occupied,
          maintenance: slot.reservationStatus == SlotStatus.outOfService || slot.reservationStatus == SlotStatus.unavailable,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(liveRevisionProvider, (previous, next) {
      _loadQueue();
    });
    final offers = _offers();
    final parked = _engine.parkedCount;
    final waiting = _engine.vehicles.where((item) => item.motion == SimMotion.queued || item.motion == SimMotion.verifying).length;
    final free = offers.where((item) => item.selectable && !_engine.isClaimed(item.code)).length;
    final selected = _engine.vehicles.where((item) => item.id == _selectedId).firstOrNull;
    final choices = selected == null
        ? const <BayOffer>[]
        : offers.where((item) => item.selectable && item.bike == selected.bike && !_engine.isClaimed(item.code)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _button(_engine.paused ? 'Resume' : 'Pause', () => _engine.paused ? _engine.resume() : _engine.pause()),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Switch(value: _autoApprove, onChanged: (value) => setState(() => _autoApprove = value)),
                const Text('Auto-approve valid passes'),
              ],
            ),
            _button('Add 5 test vehicles', () => _prepare(5)),
            _button('Add 10 test vehicles', () => _prepare(10)),
            _button('Remove test vehicles', _clearTestVehicles),
            SizedBox(
              width: 170,
              child: Row(
                children: [
                  const Text('Speed'),
                  Expanded(
                    child: Slider(
                      value: _engine.speed.clamp(0.5, 3),
                      min: 0.5,
                      max: 3,
                      onChanged: (value) => setState(() => _engine.speed = value),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$waiting at the gate  ·  ${_engine.movers} driving  ·  $parked parked  ·  $free bays free  ·  ${_engine.rejectedCount} turned away',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        if (_notice != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_notice!, style: const TextStyle(color: AppColors.occupied)),
          ),
        const SizedBox(height: 8),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final map = _map(offers);
              final panel = _panel(selected, choices);
              if (constraints.maxWidth < 900) {
                return Column(
                  children: [
                    Expanded(child: map),
                    const SizedBox(height: 8),
                    SizedBox(height: 260, child: panel),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: map),
                  const SizedBox(width: 12),
                  SizedBox(width: 300, child: panel),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _button(String label, VoidCallback onPressed) {
    return OutlinedButton(onPressed: () => setState(onPressed), child: Text(label));
  }

  Widget _map(List<BayOffer> offers) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: SimulationEngine.width,
            height: SimulationEngine.height,
            child: CustomPaint(
              painter: SimulationPainter(
                bays: offers,
                vehicles: _engine.vehicles,
                gateOpen: _engine.gateOpen,
                exitGateOpen: _engine.exitGateOpen,
                sensors: _engine.sensors,
                selectedId: _selectedId,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _gateCard(SimVehicle front) {
    final test = _testIds.contains(front.id);
    final busy = _busy.contains(front.id);
    return Card(
      color: AppColors.reserved.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('At the entry gate', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${front.plate} · ${front.bike ? 'Bike' : 'Car'} · bay ${front.slotCode ?? '-'}'),
            Text(test ? 'Test vehicle. Pass presented by the test fixture.' : 'QR pass presented and verified by the server.'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(onPressed: busy ? null : () => _approve(front), child: const Text('Approve entry')),
                PopupMenuButton<String>(
                  enabled: !busy,
                  onSelected: (reason) => _reject(front, reason),
                  itemBuilder: (context) => [for (final reason in _rejectReasons) PopupMenuItem(value: reason, child: Text(reason))],
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Text('Reject…', style: TextStyle(color: AppColors.occupied, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _panel(SimVehicle? selected, List<BayOffer> choices) {
    final front = _front;
    final listed = _engine.vehicles.where((item) => !(item.motion == SimMotion.completed && item.exitRecorded)).toList();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (front != null && !_autoApprove) _gateCard(front),
          const Text('Vehicles', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 4),
          if (listed.isEmpty) const Text('No vehicle is at the gate. A driver appears here after presenting the QR pass at the entry gate.'),
          for (final vehicle in listed)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              selected: vehicle.id == _selectedId,
              onTap: () => setState(() {
                _selectedId = vehicle.id;
                _slotChoice = null;
              }),
              title: Text('${vehicle.plate}${_testIds.contains(vehicle.id) ? '  (test)' : ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
              subtitle: Text(
                '${vehicle.bike ? 'Bike' : 'Car'} · ${_words(vehicle)}${vehicle.slotCode == null ? '' : ' · ${vehicle.slotCode}'}${vehicle.rejectReason == null ? '' : ' · ${vehicle.rejectReason}'}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          if (selected != null && selected.motion == SimMotion.rejected && selected.offstage) ...[
            const SizedBox(height: 8),
            const Text('Register as a walk-in and assign a free bay. The server saves the registration.'),
            DropdownButton<String>(
              isExpanded: true,
              value: choices.any((item) => item.code == _slotChoice) ? _slotChoice : null,
              hint: const Text('Free bay'),
              items: [for (final offer in choices) DropdownMenuItem(value: offer.code, child: Text(offer.code))],
              onChanged: (value) => setState(() => _slotChoice = value),
            ),
            FilledButton(
              onPressed: _slotChoice == null
                  ? null
                  : () async {
                      final slot = widget.slots.where((item) => item.code == _slotChoice).firstOrNull;
                      if (slot == null) {
                        return;
                      }
                      try {
                        await const StaffOperations().manualEntry(
                          slotId: slot.id,
                          plate: selected.plate,
                          vehicleType: selected.bike ? 'motorcycle' : 'car',
                        );
                        _engine.dropRejected(selected.plate);
                        await _loadQueue();
                      } on ApiException catch (error) {
                        _say(error.message);
                      }
                    },
              child: const Text('Confirm registration'),
            ),
          ],
          if (selected != null && selected.motion == SimMotion.parked) ...[
            const SizedBox(height: 8),
            FilledButton(onPressed: () => _exitSelected(selected), child: const Text('Exit selected (walk-in or test)')),
            const Text('A driver with the app pays and leaves from the phone. The vehicle then drives out here.'),
          ],
          const SizedBox(height: 12),
          const Text('Log', style: TextStyle(fontWeight: FontWeight.w800)),
          for (final line in _engine.log.take(10))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(line, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
        ],
      ),
    );
  }

  String _words(SimVehicle vehicle) {
    if (vehicle.blocked && vehicle.motion != SimMotion.queued) {
      return '${_motion(vehicle.motion)} (waiting for traffic)';
    }
    if (vehicle.motion == SimMotion.verifying && !vehicle.serverAccepted) {
      return 'At the gate, awaiting approval';
    }
    return _motion(vehicle.motion);
  }

  String _motion(SimMotion motion) {
    return switch (motion) {
      SimMotion.scheduled => 'Scheduled',
      SimMotion.incoming => 'Incoming',
      SimMotion.queued => 'In the queue',
      SimMotion.verifying => 'Verifying',
      SimMotion.authorized => 'Gate opening',
      SimMotion.rejected => 'Turned away',
      SimMotion.entering => 'Entering',
      SimMotion.moving => 'Driving to bay',
      SimMotion.parking => 'Parking',
      SimMotion.parked => 'Parked',
      SimMotion.exiting => 'Leaving',
      SimMotion.completed => 'Left the yard',
    };
  }
}
