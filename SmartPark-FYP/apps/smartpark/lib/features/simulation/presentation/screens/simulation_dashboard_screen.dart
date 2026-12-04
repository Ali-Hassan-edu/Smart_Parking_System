import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/supabase/supabase_live_sync.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';

enum _Leg { idle, openEntry, toLane, alignBay, intoBay, openExit, leaveBay, toExit, depart }

class SimulationDashboardScreen extends ConsumerStatefulWidget {
  const SimulationDashboardScreen({super.key});

  @override
  ConsumerState<SimulationDashboardScreen> createState() =>
      _SimulationDashboardScreenState();
}

class _SimulationDashboardScreenState extends ConsumerState<SimulationDashboardScreen>
    with SingleTickerProviderStateMixin {
  static const _queueKey = 'smartpark.sensor.queue';
  late final AnimationController _motion;
  final _token = TextEditingController();
  final List<String> _log = [];
  List<Map<String, dynamic>> _bookings = [];
  List<Map<String, dynamic>> _sessions = [];
  String? _bookingId;
  String? _sessionId;
  String? _slotCode;
  String? _facilityId;
  _Leg _leg = _Leg.idle;
  Offset _vehicle = YardDesign.entry;
  double _rotation = 0;
  bool _showVehicle = false;
  double _entryOpen = 0;
  double _exitOpen = 0;
  double _speed = 1;
  bool _paused = false;
  bool _offline = false;
  int _pending = 0;
  String _confirmed = 'empty';
  int _queued = 0;
  int? _latencyMs;
  DateTime? _confirmedAt;
  bool _emptyConfirmed = false;
  bool _departed = false;
  var _guide = 0;
  var _guiding = false;
  var _localPreview = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
      ..addListener(_onTick)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          unawaited(Future<void>.microtask(_onLegDone));
        }
      });
    unawaited(_loadQueueCount());
  }

  @override
  void dispose() {
    _motion.dispose();
    _token.dispose();
    super.dispose();
  }

  void _onTick() {
    if (_paused) {
      return;
    }
    final t = _motion.value;
    setState(() {
      if (_leg == _Leg.openEntry) {
        _entryOpen = t;
      } else if (_leg == _Leg.openExit) {
        _exitOpen = t;
      } else if (_leg != _Leg.idle) {
        final path = _pathFor(_leg);
        _vehicle = Offset.lerp(path.$1, path.$2, t)!;
        _rotation = math.atan2(path.$2.dy - path.$1.dy, path.$2.dx - path.$1.dx);
      }
    });
  }

  (Offset, Offset) _pathFor(_Leg leg) {
    final inbound = YardDesign.approach(_bayRect(_slotCode));
    final outbound = YardDesign.departure(_bayRect(_slotCode));
    return switch (leg) {
      _Leg.toLane => (YardDesign.pointAt(inbound, 0), YardDesign.pointAt(inbound, 1 / 3)),
      _Leg.alignBay => (YardDesign.pointAt(inbound, 1 / 3), YardDesign.pointAt(inbound, 2 / 3)),
      _Leg.intoBay => (YardDesign.pointAt(inbound, 2 / 3), YardDesign.pointAt(inbound, 1)),
      _Leg.leaveBay => (YardDesign.pointAt(outbound, 0), YardDesign.pointAt(outbound, 1 / 3)),
      _Leg.toExit => (YardDesign.pointAt(outbound, 1 / 3), YardDesign.pointAt(outbound, 2 / 3)),
      _Leg.depart => (YardDesign.pointAt(outbound, 2 / 3), YardDesign.pointAt(outbound, 1)),
      _ => (_vehicle, _vehicle),
    };
  }

  Rect _bayRect(String? code) {
    final slots = _slots();
    for (final slot in slots) {
      if (slot.code == code) {
        final x = slot.x == 0 ? 40.0 : slot.x;
        final y = slot.y == 0 ? 40.0 : slot.y;
        final w = slot.width == 0 ? 80.0 : slot.width;
        final h = slot.height == 0 ? 48.0 : slot.height;
        return Rect.fromLTWH(x, y, w, h);
      }
    }
    return const Rect.fromLTWH(140, 128, 72, 52);
  }

  List<ParkingSlot> _slots() {
    final id = _facilityId ?? '';
    return ref.read(facilitySlotsProvider(id)).maybeWhen(
      data: (items) => items,
      orElse: () => <ParkingSlot>[],
    );
  }

  void _play(_Leg leg) {
    _leg = leg;
    final milliseconds = (2200 / _speed).round().clamp(400, 12000);
    _motion.duration = Duration(milliseconds: milliseconds);
    _motion.forward(from: 0);
  }

  Future<void> _onLegDone() async {
    switch (_leg) {
      case _Leg.openEntry:
        _play(_Leg.toLane);
      case _Leg.toLane:
        _play(_Leg.alignBay);
      case _Leg.alignBay:
        _play(_Leg.intoBay);
      case _Leg.intoBay:
        _leg = _Leg.idle;
        if (_localPreview) {
          _note('Local preview only: vehicle is visually parked. No sensor reading was sent.');
          _play(_Leg.openExit);
        } else {
          await _afterParked();
        }
      case _Leg.openExit:
        _play(_Leg.leaveBay);
      case _Leg.leaveBay:
        if (_localPreview) {
          _note('Local preview only: empty readings were not sent.');
        } else {
          await _sendEmptySequence();
        }
        _play(_Leg.toExit);
      case _Leg.toExit:
        _play(_Leg.depart);
      case _Leg.depart:
        _departed = true;
        _showVehicle = false;
        _leg = _Leg.idle;
        if (_localPreview) {
          _localPreview = false;
          _note('Local preview finished. No payment, receipt, or database record was created.');
        } else {
          await _tryComplete();
        }
      case _Leg.idle:
        break;
    }
  }

  Future<void> _afterParked() async {
    final sessionId = _sessionId;
    final slot = _selectedSlot();
    if (sessionId == null || slot == null) {
      return;
    }
    try {
      await ref.read(parkingLifecycleApiProvider).confirmParked(sessionId);
      _note('${slot.code} parked on the server. Starting occupancy readings.');
    } on ApiException catch (error) {
      _note(error.message);
    }
    await _sendReadings(slot: slot, occupied: true, count: 3);
  }

  Future<void> _sendEmptySequence() async {
    final slot = _selectedSlot();
    if (slot == null) {
      return;
    }
    await _sendReadings(slot: slot, occupied: false, count: 3);
  }

  Future<void> _tryComplete() async {
    final sessionId = _sessionId;
    if (sessionId == null || !_emptyConfirmed || !_departed) {
      return;
    }
    try {
      final result = await ref.read(parkingLifecycleApiProvider).complete(sessionId);
      _note('Session completed. Receipt ${result['receiptId']}');
      ref.read(liveRevisionProvider.notifier).bump();
    } on ApiException catch (error) {
      _note(error.message);
    }
  }

  Future<void> _loadOperations() async {
    final facilityId = _facilityId;
    if (facilityId == null || facilityId.isEmpty) {
      return;
    }
    try {
      final client = SupabaseGateway.requireClient();
      final bookings = await client
          .from('bookings')
          .select('id, reference_code, status, slot_id, parking_slots(code)')
          .eq('facility_id', facilityId)
          .eq('status', 'confirmed');
      final sessions = await client
          .from('parking_sessions')
          .select('id, phase, slot_id, parking_slots(code)')
          .eq('facility_id', facilityId)
          .inFilter('phase', ['arriving', 'parked', 'exiting']);
      setState(() {
        _bookings = [for (final row in bookings) Map<String, dynamic>.from(row)];
        _sessions = [for (final row in sessions) Map<String, dynamic>.from(row)];
      });
    } on ApiException catch (error) {
      _note(error.message);
    }
  }

  Future<void> _authorizeEntry() async {
    if (!_showVehicle || _leg != _Leg.idle) {
      _note('Place the vehicle at the closed entry gate first.');
      return;
    }
    try {
      final result = await ref.read(parkingLifecycleApiProvider).decideEntry(_token.text);
      if (result['authorized'] != true) {
        _note('Entry rejected: ${result['reason'] ?? 'not authorized'}. The barrier stays closed.');
        setState(() => _showVehicle = false);
        return;
      }
      final slotId = '${result['slotId']}';
      final slot = _slots().where((item) => item.id == slotId).firstOrNull;
      setState(() {
        _sessionId = '${result['sessionId']}';
        _slotCode = slot?.code ?? _slotCode;
      });
      _note('Entry authorized for ${_slotCode ?? slotId}. Opening the barrier.');
      _play(_Leg.openEntry);
    } on ApiException catch (error) {
      _note('Entry rejected: ${error.message}');
    }
  }

  Future<void> _authorizeExit() async {
    final sessionId = _sessionId;
    if (sessionId == null) {
      _note('Choose the parked session first.');
      return;
    }
    try {
      await ref.read(parkingLifecycleApiProvider).authorizeExit(sessionId);
      _note('Exit authorized. The barrier opens, then the vehicle leaves the bay.');
      _emptyConfirmed = false;
      _departed = false;
      _play(_Leg.openExit);
    } on ApiException catch (error) {
      _note('Exit rejected: ${error.message}');
    }
  }

  ParkingSlot? _selectedSlot() {
    for (final slot in _slots()) {
      if (slot.code == _slotCode) {
        return slot;
      }
    }
    return null;
  }

  Future<void> _sendReadings({
    required ParkingSlot slot,
    required bool occupied,
    required int count,
  }) async {
    for (var index = 0; index < count; index++) {
      final event = <String, dynamic>{
        'p_event_id': UuidUtils.eventId(),
        'p_event_type': 'reading',
        'p_source': 'flutter-simulator',
        'p_facility_id': slot.facilityId,
        'p_device_id': 'sensor-${slot.code.toLowerCase()}',
        'p_timestamp': DateTime.now().toUtc().toIso8601String(),
        'p_sequence': DateTime.now().microsecondsSinceEpoch + index,
        'p_schema_version': 1,
        'p_payload': {'occupancy': occupied ? 'occupied' : 'empty'},
      };
      if (_offline) {
        await _queue(event);
        _note('${slot.code} queued ${index + 1}/$count while offline.');
        continue;
      }
      await _dispatch(event, slot.code, index + 1, count);
    }
  }

  Future<void> _dispatch(
    Map<String, dynamic> event,
    String code,
    int step,
    int total,
  ) async {
    try {
      final started = DateTime.now();
      final data = await SupabaseGateway.guard(() {
        return SupabaseGateway.requireClient().rpc(
          'process_sensor_event',
          params: event,
        );
      });
      final body = Map<String, dynamic>.from(data as Map);
      final pending = body['pendingCount'];
      final changed = body['changed'] == true;
      setState(() {
        _confirmed = '${body['confirmedOccupancy'] ?? _confirmed}';
        _pending = pending is int ? pending : _pending;
        if (changed) {
          _confirmedAt = started;
          if ('${body['confirmedOccupancy']}' == 'empty') {
            _emptyConfirmed = true;
          }
        }
      });
      final progress = changed ? 'confirmed' : '$step/$total';
      _note('$code ${event['p_payload']} $progress, pending $_pending, changed $changed');
      ref.read(liveRevisionProvider.notifier).bump();
      if (_emptyConfirmed) {
        await _tryComplete();
      }
    } on ApiException catch (error) {
      _note('$code rejected: ${error.message}');
    }
  }

  Future<void> _queue(Map<String, dynamic> event) async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_queueKey) ?? [];
    current.add(jsonEncode(event));
    await prefs.setStringList(_queueKey, current);
    setState(() => _queued = current.length);
  }

  Future<void> _loadQueueCount() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _queued = prefs.getStringList(_queueKey)?.length ?? 0);
  }

  Future<void> _replay() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getStringList(_queueKey) ?? [];
    await prefs.setStringList(_queueKey, []);
    setState(() {
      _offline = false;
      _queued = 0;
    });
    for (final raw in current) {
      final event = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      await _dispatch(event, '${event['p_device_id']}', 0, 0);
    }
  }

  void _note(String line) {
    setState(() => _log.insert(0, line));
  }

  String? _embeddedCode(Map<String, dynamic> row) {
    final slot = row['parking_slots'];
    if (slot is Map && slot['code'] != null) {
      return '${slot['code']}';
    }
    return null;
  }

  Future<void> _runGuide() async {
    final step = _guideSteps[_guide];
    switch (step.action) {
      case 'load':
        await _loadOperations();
        _note('Guided step: ${_bookings.length} confirmed arrivals loaded.');
      case 'place':
        if (_bookingId == null) {
          _note('Select a confirmed reservation before placing the vehicle.');
          return;
        }
        setState(() {
          _showVehicle = true;
          _entryOpen = 0;
          _vehicle = YardDesign.entry;
          _rotation = 0;
        });
        _note('Vehicle is waiting at the closed entry gate.');
      case 'entry':
        await _authorizeEntry();
      case 'exit':
        await _authorizeExit();
      default:
        _note(step.detail);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sync = ref.watch(supabaseLiveSyncProvider);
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
    _facilityId = facility?.id;
    final slots = ref.watch(facilitySlotsProvider(facility?.id ?? ''));
    final slotItems = slots.maybeWhen(
      data: (items) => items,
      orElse: () => <ParkingSlot>[],
    );
    if (_confirmedAt != null) {
      final matched = slotItems.any(
        (slot) => slot.code == _slotCode && slot.occupancy.name == _confirmed,
      );
      if (matched && _latencyMs == null) {
        _latencyMs = DateTime.now().difference(_confirmedAt!).inMilliseconds;
      }
    }
    final occupied = slotItems.where((slot) => slot.occupancy == OccupancyStatus.occupied).length;
    final reserved = slotItems.where((slot) => slot.reservationStatus.name == 'reserved').length;
    final bays = [
      for (final slot in slotItems)
        TwinBay(
          code: slot.code,
          rect: Rect.fromLTWH(
            slot.x == 0 ? 40 : slot.x,
            slot.y == 0 ? 40 : slot.y,
            slot.width == 0 ? 80 : slot.width,
            slot.height == 0 ? 48 : slot.height,
          ),
          occupied: slot.occupancy == OccupancyStatus.occupied,
          reserved: slot.reservationStatus.name == 'reserved',
        ),
    ];
    final available = slotItems.length - occupied - reserved;
    final canvas = AspectRatio(
      aspectRatio: YardDesign.aspect,
      child: CustomPaint(
        painter: TwinPainter(
          bays: bays,
          vehicle: _vehicle,
          rotation: _rotation,
          showVehicle: _showVehicle,
          entryOpen: _entryOpen,
          exitOpen: _exitOpen,
          route: _showVehicle && _slotCode != null
              ? YardDesign.approach(_bayRect(_slotCode))
              : const [],
        ),
      ),
    );
    final header = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('SmartPark Digital Twin', style: Theme.of(context).textTheme.titleLarge),
        Text('${facility?.name ?? 'Facility'} · Ground floor · $sync · ${_paused ? 'Paused' : _leg == _Leg.idle ? 'Idle' : 'Running'}'),
        if (_localPreview)
          const Text(
            'LOCAL PREVIEW — animation only. This is not a connected Supabase result.',
            style: TextStyle(color: AppColors.reserved, fontWeight: FontWeight.w700),
          ),
        Text('Sensor $_confirmed · $_pending of 3 readings · $_queued queued'),
        if (_latencyMs != null) Text('Last confirmed occupancy reached this screen in $_latencyMs ms.'),
      ],
    );
    final kpis = Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        _Kpi('Bays', '${slotItems.length}'),
        _Kpi('Available', '$available'),
        _Kpi('Reserved', '$reserved'),
        _Kpi('Occupied', '$occupied'),
        _Kpi('Vehicles', _showVehicle ? '1' : '0'),
        _Kpi('Queue', '$_queued'),
      ],
    );
    final guide = _GuidePanel(
      step: _guideSteps[_guide],
      index: _guide,
      total: _guideSteps.length,
      running: _guiding,
      onRun: () async {
        setState(() => _guiding = true);
        await _runGuide();
        if (mounted) {
          setState(() => _guiding = false);
        }
      },
      onNext: _guide < _guideSteps.length - 1 ? () => setState(() => _guide += 1) : null,
      onPrevious: _guide > 0 ? () => setState(() => _guide -= 1) : null,
      onStop: () => setState(() => _guide = 0),
    );
    final controls = <Widget>[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              FilledButton(
                onPressed: () {
                  setState(() {
                    _localPreview = true;
                    _showVehicle = true;
                    _entryOpen = 0;
                    _exitOpen = 0;
                    _vehicle = YardDesign.entry;
                    _rotation = 0;
                    _slotCode ??= _slots().isEmpty ? null : _slots().first.code;
                  });
                  _note('LOCAL PREVIEW. This animation does not call Supabase.');
                  _play(_Leg.openEntry);
                },
                child: const Text('Local visual preview'),
              ),
              OutlinedButton(onPressed: _loadOperations, child: const Text('Load arrivals')),
              OutlinedButton(
                onPressed: () {
                  if (_paused) {
                    setState(() => _paused = false);
                    _motion.forward();
                  } else {
                    _motion.stop();
                    setState(() => _paused = true);
                  }
                },
                child: Text(_paused ? 'Resume' : 'Pause'),
              ),
              OutlinedButton(
                onPressed: () => setState(() {
                  _showVehicle = false;
                  _leg = _Leg.idle;
                  _entryOpen = 0;
                  _exitOpen = 0;
                  _vehicle = YardDesign.entry;
                  _log.insert(0, 'Local animation reset. Database records were not changed.');
                }),
                child: const Text('Reset local view'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text('Confirmed reservations'),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final booking in _bookings)
                ChoiceChip(
                  label: Text('${booking['reference_code']} ${_embeddedCode(booking) ?? ''}'),
                  selected: booking['id'] == _bookingId,
                  onSelected: (_) => setState(() {
                    _bookingId = '${booking['id']}';
                    _slotCode = _embeddedCode(booking);
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: _bookingId == null
                ? null
                : () => setState(() {
                    _showVehicle = true;
                    _entryOpen = 0;
                    _vehicle = YardDesign.entry;
                    _rotation = 0;
                    _log.insert(0, 'Vehicle is waiting at the closed entry gate.');
                  }),
            child: const Text('Place vehicle at entry'),
          ),
          TextField(
            controller: _token,
            decoration: const InputDecoration(labelText: 'Ticket code from the driver QR'),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(
            onPressed: () async {
              setState(() {
                _localPreview = false;
                _showVehicle = true;
                _entryOpen = 0;
                _vehicle = YardDesign.entry;
                _rotation = 0;
              });
              _note('Vehicle reached the detector. The server will authorize or reject it.');
              await _authorizeEntry();
            },
            child: const Text('Detect and authorize'),
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(onPressed: _authorizeEntry, child: const Text('Authorize entry')),
          const SizedBox(height: AppSpacing.md),
          const Text('Sessions'),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final session in _sessions)
                ChoiceChip(
                  label: Text('${_embeddedCode(session) ?? 'bay'} ${session['phase']}'),
                  selected: session['id'] == _sessionId,
                  onSelected: (_) => setState(() {
                    _sessionId = '${session['id']}';
                    _slotCode = _embeddedCode(session) ?? _slotCode;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FilledButton(onPressed: _authorizeExit, child: const Text('Authorize exit')),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              const Text('Animation speed'),
              Expanded(
                child: Slider(
                  value: _speed,
                  min: 0.5,
                  max: 3,
                  onChanged: (value) => setState(() => _speed = value),
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Queue sensor events offline'),
            value: _offline,
            onChanged: (value) => setState(() => _offline = value),
          ),
          OutlinedButton(onPressed: _replay, child: const Text('Replay queued events')),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              OutlinedButton(
                onPressed: _selectedSlot() == null
                    ? null
                    : () => _sendReadings(slot: _selectedSlot()!, occupied: true, count: 1),
                child: const Text('Occupied reading'),
              ),
              OutlinedButton(
                onPressed: _selectedSlot() == null
                    ? null
                    : () => _sendReadings(slot: _selectedSlot()!, occupied: false, count: 1),
                child: const Text('Empty reading'),
              ),
              OutlinedButton(
                onPressed: _selectedSlot() == null
                    ? null
                    : () => _sendReadings(slot: _selectedSlot()!, occupied: true, count: 3),
                child: const Text('Three occupied readings'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Event log'),
          for (final line in _log.take(12)) Text(line),
    ];
    return Scaffold(
      backgroundColor: AppColors.background,
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 1000) {
            return ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [header, const SizedBox(height: AppSpacing.sm), kpis, canvas, ...controls, guide],
            );
          }
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                header,
                const SizedBox(height: AppSpacing.sm),
                kpis,
                const SizedBox(height: AppSpacing.sm),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: canvas),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 360,
                        child: ListView(children: [...controls, guide]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        ],
      ),
    );
  }
}

class _GuideStep {
  const _GuideStep(this.title, this.detail, this.action);

  final String title;
  final String detail;
  final String action;
}

const _guideSteps = <_GuideStep>[
  _GuideStep('Driver reservation', 'The driver creates the reservation. This step loads the confirmed arrivals.', 'load'),
  _GuideStep('Digital ticket', 'Ask the driver for the ticket shown once on their device, then paste it into the ticket field.', 'note'),
  _GuideStep('Vehicle arrival', 'Select the reservation, then place the virtual vehicle at the closed entry gate.', 'place'),
  _GuideStep('Ticket validation', 'Submit the ticket. The gate stays closed if the server rejects it.', 'entry'),
  _GuideStep('Entry and guidance', 'After authorization, the barrier opens and the vehicle follows the bay route.', 'note'),
  _GuideStep('Occupancy readings', 'After the vehicle parks, the simulator sends three occupied readings. Watch the 1 of 3 progress in the log.', 'note'),
  _GuideStep('Checkout and payment', 'The driver requests the quote and pays from the demo wallet. Exit stays closed until that payment succeeds.', 'note'),
  _GuideStep('Exit authorization', 'Select the paid session and authorize exit. The server must accept it before the barrier opens.', 'exit'),
  _GuideStep('Departure and receipt', 'Three empty readings run during departure. The session completes only after exit and an empty bay. The receipt id appears in the log.', 'note'),
];

class _GuidePanel extends StatelessWidget {
  const _GuidePanel({
    required this.step,
    required this.index,
    required this.total,
    required this.running,
    required this.onRun,
    required this.onNext,
    required this.onPrevious,
    required this.onStop,
  });

  final _GuideStep step;
  final int index;
  final int total;
  final bool running;
  final VoidCallback onRun;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Guided demonstration ${index + 1} of $total', style: const TextStyle(color: AppColors.secondaryText)),
          Text(step.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Text(step.detail),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(onPressed: running ? null : onRun, child: Text(running ? 'Running' : 'Run step')),
              OutlinedButton(onPressed: onPrevious, child: const Text('Previous')),
              OutlinedButton(onPressed: onNext, child: const Text('Next')),
              TextButton(onPressed: onStop, child: const Text('Restart')),
            ],
          ),
        ],
      ),
    );
  }
}
