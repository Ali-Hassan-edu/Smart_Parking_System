import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/guidance/presentation/widgets/driver_visit_map.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class OperatorDashboardScreen extends ConsumerStatefulWidget {
  const OperatorDashboardScreen({super.key});

  @override
  ConsumerState<OperatorDashboardScreen> createState() => _OperatorDashboardScreenState();
}

class _OperatorDashboardScreenState extends ConsumerState<OperatorDashboardScreen> {
  List<Map<String, dynamic>> _arrivals = const [];
  List<Map<String, dynamic>> _sessions = const [];
  String? _bookingId;
  String? _sessionId;
  VisitMotion? _hold;
  int _play = 0;
  String? _droveIn;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    try {
      // Vehicles whose driver presented a verified QR pass at the entry gate.
      final requests = await staffRows(
        'entry_requests',
        columns: 'id, booking_id, is_test, requested_at, bookings(id, reference_code, status, slot_id, parking_slots(code), vehicles(registration_number))',
        orderBy: 'requested_at',
        descending: false,
        equals: const {'status': 'waiting'},
        limit: 30,
      );
      final arrivals = [
        for (final row in requests)
          if (row['bookings'] is Map)
            {
              ...Map<String, dynamic>.from(row['bookings'] as Map),
              'requestId': row['id'],
              'isTest': row['is_test'] == true,
            },
      ];
      final sessions = await staffRows(
        'parking_sessions',
        columns: 'id, phase, slot_id, booking_id, parking_slots(code), payments(status)',
        orderBy: 'started_at',
        limit: 30,
      );
      if (!mounted) {
        return;
      }
      final openArrivals = arrivals.where((row) => row['status'] == 'confirmed').toList();
      final active = sessions.where((row) => row['phase'] != 'completed').toList();
      final incoming = active.where((row) => row['phase'] == 'arriving').toList();
      setState(() {
        _arrivals = openArrivals;
        _sessions = active;
        if (_bookingId != null &&
            !openArrivals.any((row) => row['id'] == _bookingId) &&
            !active.any((row) => row['booking_id'] == _bookingId)) {
          _bookingId = null;
          _sessionId = null;
        }
        _bookingId ??= openArrivals.isEmpty ? null : '${openArrivals.first['id']}';
        if (incoming.isNotEmpty) {
          final id = '${incoming.first['id']}';
          if (_droveIn != id) {
            _droveIn = id;
            _sessionId = id;
            final bookingId = '${incoming.first['booking_id']}';
            if (bookingId.isNotEmpty && bookingId != 'null') {
              _bookingId = bookingId;
            }
            _hold = VisitMotion.drivingIn;
            _play += 1;
          }
        }
        _error = null;
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(liveRevisionProvider, (previous, next) {
      _load();
    });
    final facility = ref.watch(facilitiesProvider).asData?.value.where((item) => item.isActive).firstOrNull;
    final slots = facility == null
        ? const <ParkingSlot>[]
        : ref.watch(facilitySlotsProvider(facility.id)).asData?.value ?? const <ParkingSlot>[];
    final arrival = _arrivals.where((row) => row['id'] == _bookingId).firstOrNull ?? (_arrivals.isEmpty ? null : _arrivals.first);
    final session = _sessionFor(arrival);
    final phase = session == null ? 'waiting' : '${session['phase']}';
    final paid = _paid(session);
    final slotId = '${session?['slot_id'] ?? arrival?['slot_id'] ?? ''}';
    final code = _code(session) ?? _code(arrival) ?? 'the bay';
    final plate = _plate(arrival);
    final motion = _motion(phase);
    final free = slots.where((slot) => slot.occupancy != OccupancyStatus.occupied).length;
    final occupied = slots.length - free;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          onPressed: () => ShellMenu.openOf(context, fallback: openOperatorMenu),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Operator'),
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
            _headline(arrival, phase, paid, code),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1.2),
          ),
          const SizedBox(height: 8),
          Text(
            _detail(arrival, phase, paid, code, plate),
            style: const TextStyle(fontSize: 16, height: 1.35, color: AppColors.onSurface),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: AppColors.occupied, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 12),
          DriverVisitMap(
            slots: slots,
            slotId: slotId.isEmpty ? null : slotId,
            reservedSlotIds: {for (final row in _arrivals) '${row['slot_id']}'},
            motion: slotId.isEmpty ? VisitMotion.gone : motion,
            play: _play,
            fleet: _otherVehicles(slots, slotId),
            onFinished: () => _onMotionFinished(session, slots, code),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => context.go(RoutePaths.operatorLiveParking),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open the yard simulation'),
            ),
          ),
          const SizedBox(height: 12),
          Text('$free open · $occupied occupied · ${slots.length} bays', style: const TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          if (arrival != null || session != null)
            PrimaryButton(
              label: _busy ? 'Working' : _action(phase, paid),
              icon: phase == 'parked' && paid ? Icons.logout : Icons.sensors,
              onPressed: _busy || phase == 'arriving' || phase == 'exiting' || (phase == 'parked' && !paid)
                  ? null
                  : () => _act(arrival, session, phase, paid),
            ),
          if (phase == 'waiting' && arrival != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _busy ? null : () => _reject(arrival),
                icon: const Icon(Icons.block, color: AppColors.occupied),
                label: const Text('Reject entry'),
              ),
            ),
          ],
          if (phase == 'parked' && !paid && session != null) ...[
            const SizedBox(height: 8),
            PrimaryButton(
              label: _busy ? 'Working' : 'Collect the fee',
              icon: Icons.payments_outlined,
              onPressed: _busy ? null : () => _collect('${session['id']}'),
            ),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _busy || slots.isEmpty ? null : () => _manual(slots),
              icon: const Icon(Icons.directions_car_filled),
              label: const Text('Manual entry'),
            ),
          ),
          if (arrival == null) ...[
            const SizedBox(height: 8),
            const Text('No driver is waiting at the entry gate. A driver appears here after presenting the QR pass. Use manual entry for a vehicle that is not registered.'),
          ],
          if (phase == 'arriving' || phase == 'exiting') ...[
            const SizedBox(height: 8),
            const Text('The yard simulation drives the vehicle and its bay sensor records the change. Keep the yard open.'),
          ],
          if (_arrivals.length > 1) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final row in _arrivals)
                  ChoiceChip(
                    label: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width - 80),
                      child: Text(
                        '${row['reference_code']} ${_code(row) ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    selected: row['id'] == (arrival?['id']),
                    onSelected: (_) => setState(() {
                      _bookingId = '${row['id']}';
                      _sessionId = null;
                      _hold = null;
                    }),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(facility?.name ?? 'SmartPark Central', style: const TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Map<String, dynamic>? _sessionFor(Map<String, dynamic>? arrival) {
    if (_sessionId != null) {
      final chosen = _sessions.where((row) => row['id'] == _sessionId).firstOrNull;
      if (chosen != null) {
        return chosen;
      }
    }
    if (arrival == null) {
      return _sessions.isEmpty ? null : _sessions.first;
    }
    return _sessions.where((row) => row['booking_id'] == arrival['id']).firstOrNull;
  }

  List<FleetMark> _otherVehicles(List<ParkingSlot> slots, String selectedSlotId) {
    final marks = <FleetMark>[];
    for (final session in _sessions) {
      final slotId = '${session['slot_id']}';
      if (slotId.isEmpty || slotId == selectedSlotId) {
        continue;
      }
      final slot = slots.where((item) => item.id == slotId).firstOrNull;
      if (slot == null || session['phase'] == 'completed') {
        continue;
      }
      final center = Offset(
        (slot.x == 0 ? 40 : slot.x) + (slot.width == 0 ? 80 : slot.width) / 2,
        (slot.y == 0 ? 40 : slot.y) + (slot.height == 0 ? 48 : slot.height) / 2,
      );
      final bike = slot.type == SlotType.motorcycle;
      if (session['phase'] == 'parked') {
        marks.add(FleetMark(at: center, bike: bike));
      } else if (session['phase'] == 'exiting') {
        marks.add(FleetMark(at: YardDesign.exit, bike: bike));
      }
    }
    return marks;
  }

  VisitMotion _motion(String phase) {
    if (_hold == VisitMotion.drivingOut) {
      return VisitMotion.drivingOut;
    }
    if (_hold == VisitMotion.drivingIn || phase == 'arriving') {
      return VisitMotion.drivingIn;
    }
    if (phase == 'parked') {
      return VisitMotion.parked;
    }
    if (phase == 'exiting') {
      return VisitMotion.drivingOut;
    }
    return VisitMotion.gone;
  }

  bool _paid(Map<String, dynamic>? session) {
    final payments = session?['payments'];
    if (payments is! List) {
      return false;
    }
    return payments.any((row) => row is Map && row['status'] == 'paid');
  }

  String? _code(Map<String, dynamic>? row) {
    final slot = row?['parking_slots'];
    if (slot is Map && slot['code'] != null) {
      return '${slot['code']}';
    }
    return null;
  }

  String _plate(Map<String, dynamic>? row) {
    final vehicle = row?['vehicles'];
    if (vehicle is Map && vehicle['registration_number'] != null) {
      return '${vehicle['registration_number']}';
    }
    return 'the vehicle';
  }

  String _headline(Map<String, dynamic>? arrival, String phase, bool paid, String code) {
    if (arrival == null && phase == 'waiting') {
      return 'Yard is clear';
    }
    return switch (phase) {
      'arriving' => 'Driving to $code',
      'parked' when paid => 'Ready to leave $code',
      'parked' => 'Parked at $code',
      'exiting' => 'Leaving $code',
      _ => 'Vehicle at the gate',
    };
  }

  String _detail(Map<String, dynamic>? arrival, String phase, bool paid, String code, String plate) {
    if (arrival == null && phase == 'waiting') {
      return 'No one is at the gate. A driver appears here after presenting a valid pass at the barrier.';
    }
    final refCode = arrival?['reference_code'] ?? '';
    return switch (phase) {
      'arriving' => '$plate is authorized for $refCode. The vehicle is driving into $code. The bay sensor then confirms it.',
      'parked' when paid => '$plate has paid. Open the exit and the vehicle drives out of $code.',
      'parked' => '$plate is in $code. The exit stays closed until the driver pays.',
      'exiting' => 'The exit is open. $plate is leaving $code.',
      _ => '$plate · $refCode is at the entry gate for $code. The QR pass was verified by the server. Approve to open the barrier, or reject.',
    };
  }

  String _action(String phase, bool paid) {
    return switch (phase) {
      'parked' when paid => 'Open the exit',
      'exiting' => 'Leaving',
      'parked' => 'Waiting for payment',
      'arriving' => 'Driving to the bay',
      _ => 'Approve entry',
    };
  }

  Future<void> _reject(Map<String, dynamic> arrival) async {
    final requestId = '${arrival['requestId'] ?? ''}';
    if (requestId.isEmpty) {
      return;
    }
    final reason = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Reject entry'),
        children: [
          for (final reason in const ['Plate does not match the pass', 'Vehicle refused by the operator'])
            SimpleDialogOption(onPressed: () => Navigator.of(context).pop(reason), child: Text(reason)),
        ],
      ),
    );
    if (reason == null || !mounted) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await const StaffOperations().rejectEntry(requestId: requestId, reason: reason);
      ref.read(liveRevisionProvider.notifier).bump();
      _bookingId = null;
      await _load();
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _act(Map<String, dynamic>? arrival, Map<String, dynamic>? session, String phase, bool paid) async {
    if (phase == 'waiting') {
      if (arrival != null) {
        await _authorize(arrival);
      }
      return;
    }
    if ((phase == 'parked' && paid) || phase == 'exiting') {
      final sessionId = '${session?['id'] ?? ''}';
      if (sessionId.isEmpty) {
        setState(() => _error = 'Choose the parked vehicle first.');
        return;
      }
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        if (phase == 'parked') {
          await ref.read(parkingLifecycleApiProvider).authorizeExit(sessionId);
        }
        if (mounted) {
          setState(() {
            _sessionId = sessionId;
            _hold = VisitMotion.drivingOut;
            _play += 1;
            _busy = false;
          });
        }
      } on ApiException catch (error) {
        if (mounted) {
          setState(() {
            _error = error.message;
            _busy = false;
          });
        }
      }
    }
  }

  Future<void> _authorize(Map<String, dynamic> arrival) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(parkingLifecycleApiProvider).staffOpenEntry('${arrival['id']}');
      ref.read(liveRevisionProvider.notifier).bump();
      await _load();
      if (mounted) {
        setState(() {
          _sessionId = '${result['sessionId']}';
          _hold = VisitMotion.drivingIn;
          _play += 1;
          _busy = false;
        });
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _busy = false;
        });
      }
    }
  }

  Future<void> _onMotionFinished(Map<String, dynamic>? session, List<ParkingSlot> slots, String code) async {
    final current = session ?? _sessions.where((row) => row['id'] == _sessionId).firstOrNull;
    final slot = slots.where((item) => item.id == '${current?['slot_id']}' || item.code == code).firstOrNull;
    final sessionId = '${current?['id'] ?? _sessionId ?? ''}';
    if (slot == null || sessionId.isEmpty) {
      return;
    }
    // This map is a preview only. The yard simulation moves the vehicle, sends the
    // bay sensor readings, and confirms parking or completion with the server.
    if (mounted) {
      setState(() => _hold = null);
    }
    await _load();
  }

  Future<void> _collect(String sessionId) async {
    if (sessionId.isEmpty) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(parkingLifecycleApiProvider).staffCollectDemoFee(sessionId);
      await _load();
      if (mounted) {
        setState(() => _busy = false);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _busy = false;
        });
      }
    }
  }

  Future<void> _manual(List<ParkingSlot> slots) async {
    final result = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _ManualEntrySheet(slots: slots),
    );
    if (result == null || !mounted) {
      return;
    }
    await _load();
    if (!mounted) {
      return;
    }
    ref.read(liveRevisionProvider.notifier).bump();
    setState(() {
      _bookingId = '${result['bookingId']}';
      _sessionId = '${result['sessionId']}';
      _hold = VisitMotion.drivingIn;
      _play += 1;
      _error = null;
    });
    ref.invalidate(facilitySlotsProvider);
  }
}

class _ManualEntrySheet extends StatefulWidget {
  const _ManualEntrySheet({required this.slots});

  final List<ParkingSlot> slots;

  @override
  State<_ManualEntrySheet> createState() => _ManualEntrySheetState();
}

class _ManualEntrySheetState extends State<_ManualEntrySheet> {
  final _plate = TextEditingController();
  var _type = 'car';
  String? _slotId;
  var _saving = false;
  String? _message;

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  List<ParkingSlot> get _bays {
    return widget.slots.where((slot) {
      if (slot.occupancy == OccupancyStatus.occupied || slot.operationalAvailability != 'available') {
        return false;
      }
      if (_type == 'motorcycle') {
        return slot.type == SlotType.motorcycle;
      }
      return slot.type == SlotType.car || slot.type == SlotType.ev;
    }).toList();
  }

  Future<void> _save() async {
    final plate = _plate.text.trim();
    if (plate.isEmpty || _slotId == null) {
      setState(() => _message = 'Enter the plate and choose a free bay.');
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      final result = await const StaffOperations().manualEntry(
        slotId: _slotId!,
        plate: plate,
        vehicleType: _type,
      );
      if (mounted) {
        Navigator.of(context).pop(result);
      }
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _message = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bays = _bays;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
      child: ListView(
        shrinkWrap: true,
        children: [
          const Text(
            'Manual entry',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          const Text('Use this when the plate is not registered. The vehicle is admitted and drives to the bay.'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _type == 'car'
                    ? FilledButton(onPressed: () {}, child: const Text('Car'))
                    : OutlinedButton(
                        onPressed: () => setState(() {
                          _type = 'car';
                          _slotId = null;
                        }),
                        child: const Text('Car'),
                      ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _type == 'motorcycle'
                    ? FilledButton(onPressed: () {}, child: const Text('Bike'))
                    : OutlinedButton(
                        onPressed: () => setState(() {
                          _type = 'motorcycle';
                          _slotId = null;
                        }),
                        child: const Text('Bike'),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: ValueKey(_type),
            initialValue: bays.any((item) => item.id == _slotId) ? _slotId : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Free bay'),
            items: [
              for (final bay in bays) DropdownMenuItem(value: bay.id, child: Text(bay.code)),
            ],
            onChanged: (value) => setState(() => _slotId = value),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _plate,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Plate'),
          ),
          if (_message != null) ...[
            const SizedBox(height: 8),
            Text(_message!, style: const TextStyle(color: AppColors.occupied, fontWeight: FontWeight.w700)),
          ],
          if (bays.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('No free bay matches this vehicle.'),
            ),
          const SizedBox(height: 16),
          PrimaryButton(
            label: _saving ? 'Saving' : 'Admit vehicle',
            onPressed: _saving ? null : _save,
          ),
        ],
      ),
    );
  }
}
