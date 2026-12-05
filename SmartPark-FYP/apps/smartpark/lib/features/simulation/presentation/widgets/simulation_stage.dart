import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/simulation/data/yard_snapshot_api.dart';
import 'package:smartpark/features/simulation/domain/simulation_engine.dart';
import 'package:smartpark/features/simulation/presentation/painters/simulation_painter.dart';
import 'package:smartpark/features/simulation/presentation/yard_feedback.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';

/// Operator yard. Vehicles come from the server: a driver who presented a QR pass at the
/// entry gate waits here until the operator approves or rejects. The animation drives each
/// approved vehicle to its bay, the bay sensor confirms parking, and paid sessions drive out.
class SimulationStage extends ConsumerStatefulWidget {
  const SimulationStage({
    required this.facilityId,
    required this.slots,
    this.fixturesEnabled = false,
    this.reduceMotion = false,
    this.overview,
    super.key,
  });

  final String facilityId;
  final List<ParkingSlot> slots;
  final bool fixturesEnabled;
  final bool reduceMotion;
  final Widget? overview;

  @override
  ConsumerState<SimulationStage> createState() => _SimulationStageState();
}

class _SimulationStageState extends ConsumerState<SimulationStage>
    with SingleTickerProviderStateMixin {
  static const _denials = {
    'TICKET_EXPIRED',
    'TICKET_ALREADY_USED',
    'BOOKING_NOT_FOUND',
    'NOT_AT_GATE',
  };
  static const _rejectReasons = [
    'Plate does not match the pass',
    'Vehicle refused by the operator',
  ];

  final _engine = SimulationEngine();
  final _busy = <String>{};
  final _requestIds = <String, String>{};
  final _testIds = <String>{};
  final _transitionFailures = <String, YardTransitionFailure>{};
  final _autoFailures = <String>{};
  final _mapScroll = ScrollController();
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  double _accumulator = 0;
  static const _step = 1 / 60;
  bool _autoApprove = false;
  bool _loading = false;
  bool _hasSnapshot = false;
  bool _reloadAgain = false;
  bool _fixtureBusy = false;
  String? _selectedId;
  String? _slotChoice;
  String? _notice;
  String? _queueError;
  SimLogKind _noticeKind = SimLogKind.control;

  @override
  void initState() {
    super.initState();
    _engine.awaitServer = true;
    _engine.offers = _offers();
    _engine.start();
    _ticker = createTicker(_onTick);
    Future<void>.microtask(_loadQueue);
  }

  @override
  void didUpdateWidget(SimulationStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    // An empty list means the slots are reloading; keep the bays the yard already knows.
    if (!identical(oldWidget.slots, widget.slots) && widget.slots.isNotEmpty) {
      _engine.offers = _offers();
      if (oldWidget.slots.length != widget.slots.length ||
          widget.slots.any(
            (slot) => !oldWidget.slots.any(
              (old) => old.id == slot.id && old.code == slot.code,
            ),
          )) {
        unawaited(_loadQueue());
      }
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _mapScroll.dispose();
    super.dispose();
  }

  void _onTick(Duration elapsed) {
    final raw = (elapsed - _last).inMicroseconds / 1000000;
    _last = elapsed;
    if (!mounted || raw <= 0 || _engine.paused) {
      return;
    }
    _accumulator += math.min(raw, 0.1);
    while (_accumulator >= _step) {
      _engine.tick(_step);
      _accumulator -= _step;
    }
    _recordPendingTransitions();
    _autoApproveFront();
    _syncTicker();
    setState(() {});
  }

  void _syncTicker() {
    final animated =
        _engine.gateOpen > 0 ||
        _engine.exitGateOpen > 0 ||
        _engine.vehicles.any(
          (item) => switch (item.motion) {
            SimMotion.queued =>
              item.queueIndex == 0 ||
                  item.position != SimulationEngine.queueMark(item.queueIndex),
            SimMotion.verifying => item.serverAccepted,
            SimMotion.rejected => !item.offstage,
            SimMotion.parked || SimMotion.completed => false,
            _ => true,
          },
        );
    if (!_engine.paused && animated) {
      if (!_ticker.isActive) {
        _last = Duration.zero;
        _accumulator = 0;
        _ticker.start();
      }
    } else {
      _ticker.stop();
    }
  }

  void _togglePause() {
    if (_engine.paused) {
      _engine.resume();
      _recordPendingTransitions();
      _autoApproveFront();
    } else {
      _engine.pause();
    }
    _syncTicker();
    setState(() {});
  }

  SimVehicle? get _front {
    final waiting =
        _engine.vehicles
            .where(
              (item) =>
                  item.motion == SimMotion.verifying && !item.serverAccepted,
            )
            .toList()
          ..sort((a, b) => a.queueIndex.compareTo(b.queueIndex));
    return waiting.firstOrNull;
  }

  void _autoApproveFront() {
    final front = _front;
    if (_engine.paused ||
        _fixtureBusy ||
        !_autoApprove ||
        front == null ||
        _busy.contains(front.id) ||
        _autoFailures.contains(front.id)) {
      return;
    }
    unawaited(_approve(front));
  }

  Future<void> _approve(SimVehicle vehicle) async {
    final bookingId = vehicle.bookingId;
    if (bookingId == null || _fixtureBusy || _busy.contains(vehicle.id)) {
      return;
    }
    setState(() => _busy.add(vehicle.id));
    try {
      final result = await ref
          .read(parkingLifecycleApiProvider)
          .staffOpenEntry(bookingId);
      if (!mounted) return;
      final slot = widget.slots
          .where((item) => item.id == result['slotId'])
          .firstOrNull;
      _engine.acceptFromServer(
        vehicle.id,
        slot?.code ?? '',
        '${result['sessionId'] ?? ''}',
      );
      _requestIds.remove(vehicle.id);
      _say('Entry approved for ${vehicle.plate}.');
    } on ApiException catch (error) {
      final message = yardActionMessage(
        error,
        'Entry could not be approved. Refresh the queue before retrying.',
      );
      final code = error.code;
      if (code != null && _denials.contains(code)) {
        try {
          await const StaffOperations().noteEntryDenial(
            bookingId: bookingId,
            reason: code,
          );
        } catch (_) {
          // The refusal is still shown on the vehicle.
        }
        if (mounted) _engine.rejectFromServer(vehicle.id, message);
      }
      _autoFailures.add(vehicle.id);
      _say(message);
    } catch (_) {
      _autoFailures.add(vehicle.id);
      _say('Entry could not be approved. Check the connection and try again.');
    } finally {
      _finishAction(vehicle.id);
    }
  }

  Future<void> _reject(SimVehicle vehicle, String reason) async {
    final requestId = _requestIds[vehicle.id];
    if (requestId == null || _fixtureBusy || _busy.contains(vehicle.id)) {
      return;
    }
    setState(() => _busy.add(vehicle.id));
    try {
      await const StaffOperations().rejectEntry(
        requestId: requestId,
        reason: reason,
      );
      if (!mounted) return;
      _requestIds.remove(vehicle.id);
      _engine.rejectFromServer(vehicle.id, reason);
      _say('Entry refused for ${vehicle.plate}: $reason');
    } catch (error) {
      _say(
        yardActionMessage(
          error,
          'The rejection could not be saved. Refresh the queue before retrying.',
        ),
      );
    } finally {
      _finishAction(vehicle.id);
    }
  }

  void _recordPendingTransitions() {
    if (_engine.paused || _fixtureBusy) return;
    for (final vehicle in _engine.vehicles) {
      if (_transitionFailures.containsKey(vehicle.id)) continue;
      if (vehicle.motion == SimMotion.parked && !vehicle.parkRecorded ||
          vehicle.motion == SimMotion.completed && !vehicle.exitRecorded) {
        unawaited(_commitTransition(vehicle));
      }
    }
  }

  Future<void> _commitTransition(SimVehicle vehicle) async {
    final sessionId = vehicle.sessionId;
    final exiting =
        vehicle.motion == SimMotion.completed && !vehicle.exitRecorded;
    final parking = vehicle.motion == SimMotion.parked && !vehicle.parkRecorded;
    if ((!exiting && !parking) ||
        sessionId == null ||
        sessionId.isEmpty ||
        _engine.paused ||
        _fixtureBusy ||
        !_busy.add(vehicle.id)) {
      return;
    }
    setState(() {});
    try {
      await ref
          .read(parkingLifecycleApiProvider)
          .commitYardTransition(sessionId, exiting: exiting);
      if (!mounted) return;
      _transitionFailures.remove(vehicle.id);
      if (exiting) {
        _engine.confirmExit(vehicle.id);
        _engine.record(
          '${vehicle.plate} left ${vehicle.slotCode}. The server released the bay and issued the receipt.',
          SimLogKind.confirmed,
        );
      } else {
        vehicle.parkRecorded = true;
        _engine.record(
          '${vehicle.plate} is confirmed parked in ${vehicle.slotCode}.',
          SimLogKind.confirmed,
        );
      }
    } catch (error) {
      if (!mounted) return;
      final failure = YardTransitionFailure.fromError(error);
      if (_transitionFailures[vehicle.id] != failure) {
        _engine.record(
          '${exiting ? 'Exit' : 'Parking'} not confirmed for ${vehicle.plate}.',
          SimLogKind.attention,
        );
      }
      _transitionFailures[vehicle.id] = failure;
    } finally {
      _finishAction(vehicle.id);
    }
  }

  void _finishAction(String id) {
    if (!mounted) return;
    setState(() => _busy.remove(id));
    _syncTicker();
    ref.read(liveRevisionProvider.notifier).bump();
  }

  Future<void> _loadQueue() async {
    if (!mounted) return;
    if (_loading) {
      _reloadAgain = true;
      return;
    }
    setState(() => _loading = true);
    try {
      final (:requests, :sessions) = await ref
          .read(yardSnapshotApiProvider)
          .load(widget.facilityId);
      if (!mounted) return;

      _requestIds.clear();
      final withSession = <String>{};
      for (final row in sessions) {
        final id = '${row['booking_id']}';
        final booking = _asMap(row['bookings']);
        final vehicle = _asMap(booking?['vehicles']);
        final plate =
            '${vehicle?['registration_number'] ?? booking?['reference_code'] ?? id}';
        final bike = vehicle?['vehicle_type'] == 'motorcycle';
        final code = '${_asMap(row['parking_slots'])?['code'] ?? ''}';
        final sessionId = '${row['id']}';
        withSession.add(id);
        if (booking?['is_test'] == true) {
          _testIds.add(id);
        }
        switch (row['phase']) {
          case 'arriving':
            _engine.ensureQueued(
              id: id,
              plate: plate,
              driverId: id,
              bookingId: id,
              bike: bike,
              slotCode: code,
            );
            final existing = _engine.vehicles
                .where((item) => item.id == id)
                .firstOrNull;
            if (existing != null && !existing.serverAccepted) {
              _engine.acceptFromServer(id, code, sessionId);
            }
          case 'parked':
            _engine.placeParked(
              id: id,
              plate: plate,
              driverId: id,
              bike: bike,
              slotCode: code,
              sessionId: sessionId,
              bookingId: id,
            );
            _transitionFailures.remove(id);
          case 'exiting':
            _engine.placeParked(
              id: id,
              plate: plate,
              driverId: id,
              bike: bike,
              slotCode: code,
              sessionId: sessionId,
              bookingId: id,
            );
            if (_engine.vehicles
                    .where((item) => item.id == id)
                    .firstOrNull
                    ?.motion !=
                SimMotion.completed) {
              _transitionFailures.remove(id);
            }
            _engine.beginExit(id);
        }
      }

      final waiting = <String>{};
      for (final row in requests) {
        final id = '${row['booking_id']}';
        if (withSession.contains(id)) continue;
        final booking = _asMap(row['bookings']);
        final vehicle = _asMap(booking?['vehicles']);
        waiting.add(id);
        _requestIds[id] = '${row['id']}';
        if (row['is_test'] == true) {
          _testIds.add(id);
        }
        _engine.ensureQueued(
          id: id,
          plate:
              '${vehicle?['registration_number'] ?? booking?['reference_code'] ?? id}',
          driverId: id,
          bookingId: id,
          bike: vehicle?['vehicle_type'] == 'motorcycle',
          slotCode: _asMap(booking?['parking_slots'])?['code']?.toString(),
        );
      }

      // A vehicle that is no longer waiting (cancelled, expired, or refused from another screen) leaves the queue.
      for (final vehicle in _engine.vehicles.toList()) {
        final queued =
            vehicle.motion == SimMotion.queued ||
            vehicle.motion == SimMotion.verifying;
        if (_busy.contains(vehicle.id)) continue;
        if (vehicle.serverAccepted && !withSession.contains(vehicle.id)) {
          if (vehicle.motion == SimMotion.completed) {
            _engine.confirmExit(vehicle.id);
          }
          _engine.remove(vehicle.id);
          _transitionFailures.remove(vehicle.id);
        } else if (queued &&
            !vehicle.serverAccepted &&
            !waiting.contains(vehicle.id) &&
            !withSession.contains(vehicle.id)) {
          _engine.rejectFromServer(vehicle.id, 'No longer waiting at the gate');
        }
      }
      _autoFailures.removeWhere((id) => !waiting.contains(id));
      _syncTicker();
      _autoApproveFront();
      setState(() {
        _hasSnapshot = true;
        _queueError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _queueError = yardActionMessage(
          error,
          'The vehicle list may be out of date. Refresh to check the latest gate and visit status.',
        );
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
        if (_reloadAgain) {
          _reloadAgain = false;
          Future<void>.microtask(_loadQueue);
        }
      }
    }
  }

  Map<String, dynamic>? _asMap(Object? value) =>
      value is Map ? Map<String, dynamic>.from(value) : null;

  Future<void> _prepare(int count) async {
    if (_fixtureBusy || _busy.isNotEmpty || !widget.fixturesEnabled) return;
    setState(() => _fixtureBusy = true);
    _say(
      'Preparing the $count-vehicle test at the entry gate.',
      SimLogKind.control,
    );
    try {
      await const StaffOperations().prepareGateFixture(count: count);
      if (!mounted) return;
      _forgetLocalFixtures();
      await _loadQueue();
      _say(
        'The $count-vehicle gate test is ready. This replaces the previous test.',
        SimLogKind.confirmed,
      );
    } catch (error) {
      _say(
        yardActionMessage(
          error,
          'The gate test could not be prepared. Refresh the queue before retrying.',
        ),
      );
    } finally {
      _finishFixtureAction();
    }
  }

  Future<void> _clearTestVehicles() async {
    if (_fixtureBusy || _busy.isNotEmpty || !widget.fixturesEnabled) return;
    setState(() => _fixtureBusy = true);
    try {
      await const StaffOperations().clearGateFixture();
      if (!mounted) return;
      _forgetLocalFixtures();
      await _loadQueue();
      _say(
        'Test vehicles were cleared. Customer bookings were not changed.',
        SimLogKind.confirmed,
      );
    } catch (error) {
      _say(
        yardActionMessage(
          error,
          'Test vehicles could not be cleared. Refresh the queue before retrying.',
        ),
      );
    } finally {
      _finishFixtureAction();
    }
  }

  void _forgetLocalFixtures() {
    for (final id in _testIds) {
      _engine.remove(id);
      _requestIds.remove(id);
      _transitionFailures.remove(id);
      _autoFailures.remove(id);
    }
    _testIds.clear();
  }

  void _finishFixtureAction() {
    if (!mounted) return;
    setState(() => _fixtureBusy = false);
    _recordPendingTransitions();
    _autoApproveFront();
    ref.read(liveRevisionProvider.notifier).bump();
  }

  Future<void> _exitSelected(SimVehicle vehicle) async {
    final sessionId = vehicle.sessionId;
    if (sessionId == null || sessionId.isEmpty) {
      _say('This vehicle has no server session yet.');
      return;
    }
    if (_fixtureBusy || !_busy.add(vehicle.id)) return;
    setState(() {});
    final api = ref.read(parkingLifecycleApiProvider);
    try {
      await api.staffCollectDemoFee(sessionId);
      if (!mounted) return;
      await api.authorizeExit(sessionId);
      if (!mounted) return;
      _engine.beginExit(vehicle.id);
      _say(
        '${vehicle.plate} is leaving. The bay remains held until the server confirms the exit.',
        SimLogKind.confirmed,
      );
    } catch (error) {
      _say(
        yardActionMessage(
          error,
          'The exit could not be authorized. Refresh the queue before retrying.',
        ),
      );
    } finally {
      _finishAction(vehicle.id);
    }
  }

  void _say(String message, [SimLogKind kind = SimLogKind.attention]) {
    if (mounted) {
      setState(() {
        _notice = message;
        _noticeKind = kind;
        _engine.record(message, kind);
      });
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
          maintenance:
              slot.reservationStatus == SlotStatus.outOfService ||
              slot.reservationStatus == SlotStatus.unavailable,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(liveRevisionProvider, (previous, next) {
      _loadQueue();
    });
    final offers = _offers();
    final parked = _engine.vehicles
        .where((item) => item.motion == SimMotion.parked && item.parkRecorded)
        .length;
    final waiting = _engine.vehicles
        .where(
          (item) =>
              item.motion == SimMotion.queued ||
              item.motion == SimMotion.verifying,
        )
        .length;
    final selected = _engine.vehicles
        .where((item) => item.id == _selectedId)
        .firstOrNull;
    final choices = selected == null
        ? const <BayOffer>[]
        : offers
              .where(
                (item) =>
                    item.selectable &&
                    item.bike == selected.bike &&
                    !_engine.isClaimed(item.code),
              )
              .toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 1120;
        final map = _map(offers);
        final panel = _panel(selected, choices);
        final activity = _activity();
        return ListView(
          padding: EdgeInsets.all(wide ? 24 : 16),
          children: [
            if (widget.overview != null) ...[
              widget.overview!,
              const SizedBox(height: 12),
            ],
            _controls(waiting, parked),
            if (_transitionFailures.containsValue(
              YardTransitionFailure.unavailable,
            )) ...[
              const SizedBox(height: 12),
              _message(
                title: 'Yard confirmations are unavailable',
                detail:
                    'This server does not currently offer yard confirmations. Affected visits remain pending here. If this persists, contact the system administrator.',
                attention: true,
              ),
            ],
            if (_queueError != null) ...[
              const SizedBox(height: 12),
              _message(
                title: 'Could not refresh the yard queue',
                detail: _queueError!,
                attention: true,
                action: TextButton.icon(
                  onPressed: _loading ? null : _loadQueue,
                  icon: const Icon(Icons.refresh),
                  label: Text(_loading ? 'Refreshing…' : 'Refresh queue'),
                ),
              ),
            ],
            if (_notice != null) ...[
              const SizedBox(height: 12),
              _message(
                title: _notice!,
                attention: _noticeKind == SimLogKind.attention,
              ),
            ],
            const SizedBox(height: 12),
            if (wide)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [map, const SizedBox(height: 12), activity],
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: (constraints.maxWidth * 0.26).clamp(280.0, 360.0),
                    child: panel,
                  ),
                ],
              )
            else ...[
              map,
              const SizedBox(height: 12),
              panel,
              const SizedBox(height: 12),
              activity,
            ],
          ],
        );
      },
    );
  }

  Widget _controls(int waiting, int parked) {
    return _section(
      title: 'Simulation controls',
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _togglePause,
              icon: Icon(_engine.paused ? Icons.play_arrow : Icons.pause),
              label: Text(_engine.paused ? 'Resume' : 'Pause'),
            ),
            MergeSemantics(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: _autoApprove,
                    onChanged: (value) {
                      setState(() {
                        _autoApprove = value;
                        _engine.record(
                          value
                              ? 'Auto-approval enabled.'
                              : 'Auto-approval disabled.',
                          SimLogKind.control,
                        );
                      });
                      _autoApproveFront();
                    },
                  ),
                  const Flexible(child: Text('Auto-approve valid passes')),
                ],
              ),
            ),
            SizedBox(
              width: 216,
              child: Row(
                children: [
                  Text('Speed ${_engine.speed.toStringAsFixed(2)}×'),
                  Expanded(
                    child: Slider(
                      value: _engine.speed.clamp(0.5, 3),
                      min: 0.5,
                      max: 3,
                      divisions: 10,
                      label: '${_engine.speed.toStringAsFixed(2)}×',
                      semanticFormatterCallback: (value) =>
                          '$value times speed',
                      onChanged: (value) =>
                          setState(() => _engine.speed = value),
                      onChangeEnd: (value) => setState(
                        () => _engine.record(
                          'Speed set to ${value.toStringAsFixed(2)}×.',
                          SimLogKind.control,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (widget.fixturesEnabled)
              PopupMenuButton<int>(
                tooltip: 'Gate tests',
                enabled: !_fixtureBusy && _busy.isEmpty,
                onSelected: (count) =>
                    count == 0 ? _clearTestVehicles() : _prepare(count),
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 5, child: Text('Run 5-vehicle test')),
                  PopupMenuItem(value: 10, child: Text('Run 10-vehicle test')),
                  PopupMenuItem(value: 0, child: Text('Clear test vehicles')),
                ],
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                  child: Text('Gate tests ▾'),
                ),
              ),
          ],
        ),
        const Divider(),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            Text('$waiting at the gate'),
            Text('${_engine.movers} driving'),
            Text('$parked confirmed parked'),
            Text('${_engine.rejectedCount} turned away'),
          ],
        ),
      ],
    );
  }

  Widget _section({required String title, required List<Widget> children}) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _message({
    required String title,
    required bool attention,
    String? detail,
    Widget? action,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: attention ? colors.errorContainer : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              attention ? Icons.warning_amber : Icons.info_outline,
              color: attention
                  ? colors.onErrorContainer
                  : colors.onSecondaryContainer,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: attention
                            ? colors.onErrorContainer
                            : colors.onSecondaryContainer,
                      ),
                    ),
                  ),
                  if (detail != null) Text(detail),
                  ?action,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _map(List<BayOffer> offers) {
    const minimumWidth = 740.0;
    return _section(
      title: 'Yard map',
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final map = AspectRatio(
              aspectRatio: SimulationEngine.width / SimulationEngine.height,
              child: CustomPaint(
                painter: SimulationPainter(
                  bays: offers,
                  vehicles: _engine.vehicles,
                  gateOpen: _engine.gateOpen,
                  exitGateOpen: _engine.exitGateOpen,
                  sensors: _engine.sensors,
                  selectedId: _selectedId,
                  reduceMotion: widget.reduceMotion,
                ),
              ),
            );
            if (constraints.maxWidth >= minimumWidth) return map;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Scrollbar(
                  controller: _mapScroll,
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    controller: _mapScroll,
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(width: minimumWidth, child: map),
                  ),
                ),
                const Text('Scroll across to see the full yard.'),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        const Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            _MapKey('Free', AppColors.available),
            _MapKey('Reserved or held', AppColors.reserved),
            _MapKey('Occupied', AppColors.occupied),
            _MapKey('Unavailable', AppColors.offline),
          ],
        ),
      ],
    );
  }

  Widget _gateCard(SimVehicle front) {
    final test = _testIds.contains(front.id);
    final busy = _fixtureBusy || _busy.contains(front.id);
    return Card(
      color: AppColors.reserved.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'At the entry gate',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              '${front.plate} · ${front.bike ? 'Bike' : 'Car'} · bay ${front.slotCode ?? '-'}',
            ),
            Text(
              test
                  ? 'Test vehicle. Pass presented by the test fixture.'
                  : 'QR pass presented and verified by the server.',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: busy ? null : () => _approve(front),
                  child: const Text('Approve entry'),
                ),
                PopupMenuButton<String>(
                  enabled: !busy,
                  onSelected: (reason) => _reject(front, reason),
                  itemBuilder: (context) => [
                    for (final reason in _rejectReasons)
                      PopupMenuItem(value: reason, child: Text(reason)),
                  ],
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Text(
                      'Reject…',
                      style: TextStyle(
                        color: AppColors.occupied,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
    final listed = _engine.vehicles
        .where(
          (item) => !(item.motion == SimMotion.completed && item.exitRecorded),
        )
        .toList();
    return _section(
      title: 'Vehicles',
      children: [
        if (front != null &&
            (!_autoApprove || _autoFailures.contains(front.id)))
          _gateCard(front),
        if (listed.isEmpty)
          Text(
            _hasSnapshot
                ? 'No vehicles in the yard. A driver appears after presenting a pass at the entry gate.'
                : _queueError != null
                ? 'Vehicle status is not available yet.'
                : 'Loading the yard queue…',
          ),
        for (final vehicle in [
          ...listed.where((item) => _transitionFailures.containsKey(item.id)),
          ...listed.where((item) => !_transitionFailures.containsKey(item.id)),
        ]) ...[
          _vehicleRow(vehicle),
          if (vehicle.id == selected?.id)
            ..._selectedControls(vehicle, choices),
        ],
      ],
    );
  }

  Widget _vehicleRow(SimVehicle vehicle) {
    final theme = Theme.of(context);
    final failure = _transitionFailures[vehicle.id];
    final confirming = _busy.contains(vehicle.id);
    final exiting = vehicle.motion == SimMotion.completed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          selectedTileColor: theme.colorScheme.secondaryContainer,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          selected: vehicle.id == _selectedId,
          onTap: () => setState(() {
            _selectedId = vehicle.id;
            _slotChoice = null;
          }),
          title: Text(
            '${vehicle.plate}${_testIds.contains(vehicle.id) ? ' (test)' : ''}',
            style: theme.textTheme.titleSmall,
          ),
          subtitle: Text(
            '${vehicle.bike ? 'Bike' : 'Car'}${vehicle.slotCode == null ? '' : ' · Bay ${vehicle.slotCode}'}\n'
            '${_words(vehicle)}${vehicle.rejectReason == null ? '' : ' · ${vehicle.rejectReason}'}',
          ),
        ),
        if (failure != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _engine.paused
                      ? 'Resume the simulation to retry.'
                      : failure.nextStep,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                TextButton.icon(
                  onPressed: _engine.paused || _fixtureBusy || confirming
                      ? null
                      : () => _commitTransition(vehicle),
                  icon: const Icon(Icons.refresh),
                  label: Text(
                    confirming
                        ? 'Checking with server…'
                        : exiting
                        ? 'Retry exit confirmation'
                        : 'Retry parking confirmation',
                  ),
                ),
              ],
            ),
          ),
        const Divider(height: 1),
      ],
    );
  }

  List<Widget> _selectedControls(SimVehicle selected, List<BayOffer> choices) {
    return [
      if (selected.motion == SimMotion.rejected && selected.offstage) ...[
        const SizedBox(height: 8),
        const Text(
          'Register as a walk-in and assign a free bay. The server saves the registration.',
        ),
        DropdownButton<String>(
          isExpanded: true,
          value: choices.any((item) => item.code == _slotChoice)
              ? _slotChoice
              : null,
          hint: const Text('Free bay'),
          items: [
            for (final offer in choices)
              DropdownMenuItem(value: offer.code, child: Text(offer.code)),
          ],
          onChanged: (value) => setState(() => _slotChoice = value),
        ),
        FilledButton(
          onPressed:
              _slotChoice == null || _fixtureBusy || _busy.contains(selected.id)
              ? null
              : () async {
                  final slot = widget.slots
                      .where((item) => item.code == _slotChoice)
                      .firstOrNull;
                  if (slot == null) {
                    return;
                  }
                  if (!_busy.add(selected.id)) return;
                  setState(() {});
                  try {
                    await const StaffOperations().manualEntry(
                      slotId: slot.id,
                      plate: selected.plate,
                      vehicleType: selected.bike ? 'motorcycle' : 'car',
                    );
                    if (!mounted) return;
                    _engine.remove(selected.id);
                    await _loadQueue();
                  } catch (error) {
                    _say(
                      yardActionMessage(
                        error,
                        'The walk-in could not be saved. Refresh the queue before retrying.',
                      ),
                    );
                  } finally {
                    _finishAction(selected.id);
                  }
                },
          child: const Text('Confirm registration'),
        ),
      ],
      if (selected.motion == SimMotion.parked && selected.parkRecorded) ...[
        const SizedBox(height: 8),
        FilledButton(
          onPressed: _fixtureBusy || _busy.contains(selected.id)
              ? null
              : () => _exitSelected(selected),
          child: const Text('Exit selected (walk-in or test)'),
        ),
        const Text(
          'A driver with the app pays and leaves from the phone. The vehicle then drives out here.',
        ),
      ],
    ];
  }

  Widget _activity() {
    return _section(
      title: 'Simulation activity',
      children: [
        for (final event in _engine.timeline.take(10))
          ActivityEntry(
            key: ValueKey(event.id),
            title: event.message,
            detail: 'Yard timeline',
            time:
                '+${(event.elapsed.inMilliseconds / 1000).toStringAsFixed(1)} s',
            icon: switch (event.kind) {
              SimLogKind.control => Icons.tune,
              SimLogKind.attention => Icons.warning_amber,
              SimLogKind.confirmed => Icons.task_alt,
              SimLogKind.movement => Icons.route_outlined,
            },
            status: switch (event.kind) {
              SimLogKind.control => 'Control',
              SimLogKind.attention => 'Needs attention',
              SimLogKind.confirmed => 'Confirmed',
              SimLogKind.movement => 'Movement',
            },
            color: switch (event.kind) {
              SimLogKind.attention => AppColors.occupied,
              SimLogKind.confirmed => AppColors.available,
              _ => AppColors.accent,
            },
          ),
      ],
    );
  }

  String _words(SimVehicle vehicle) {
    if (vehicle.blocked && vehicle.motion != SimMotion.queued) {
      return '${_motion(vehicle.motion)} (waiting for traffic)';
    }
    if (vehicle.motion == SimMotion.verifying && !vehicle.serverAccepted) {
      return 'At the gate, awaiting approval';
    }
    if (vehicle.motion == SimMotion.parked && !vehicle.parkRecorded) {
      return _transitionFailures.containsKey(vehicle.id)
          ? 'Parking not confirmed · Bay held'
          : 'Parking confirmation pending';
    }
    if (vehicle.motion == SimMotion.completed && !vehicle.exitRecorded) {
      return _transitionFailures.containsKey(vehicle.id)
          ? 'Exit not confirmed · Bay held'
          : 'Exit confirmation pending';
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

class _MapKey extends StatelessWidget {
  const _MapKey(this.label, this.color);

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(label, style: Theme.of(context).textTheme.bodySmall),
      ),
    ],
  );
}
