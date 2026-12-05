import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_live_sync.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/guidance/presentation/widgets/driver_visit_map.dart';
import 'package:smartpark/features/operator_dashboard/presentation/providers/operator_feed_provider.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_booking_feed.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_event_feed.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class OperatorDashboardScreen extends ConsumerStatefulWidget {
  const OperatorDashboardScreen({super.key});

  @override
  ConsumerState<OperatorDashboardScreen> createState() =>
      _OperatorDashboardScreenState();
}

class _OperatorDashboardScreenState
    extends ConsumerState<OperatorDashboardScreen> {
  List<Map<String, dynamic>> _arrivals = const [];
  List<Map<String, dynamic>> _sessions = const [];
  String? _bookingId;
  String? _sessionId;
  bool _busy = false;
  bool _loading = true;
  String? _facilityId;
  int _loadVersion = 0;
  String? _loadError;
  String? _error;

  @override
  void initState() {
    super.initState();
    ref.listenManual(staffYardFacilityProvider, (previous, next) {
      if (_facilityId == next?.id) return;
      setState(() {
        _facilityId = next?.id;
        _arrivals = const [];
        _sessions = const [];
        _bookingId = _sessionId = null;
        _loading = true;
        _loadError = _error = null;
      });
      _load();
    }, fireImmediately: true);
  }

  Future<void> _load() async {
    if (!mounted) return;
    final version = ++_loadVersion;
    final facilityId = _facilityId;
    if (facilityId == null) return;
    final api = ref.read(operatorFeedApiProvider);
    try {
      // Vehicles whose driver presented a verified QR pass at the entry gate.
      final requests = await staffRows(
        'entry_requests',
        columns:
            'id, booking_id, is_test, requested_at, bookings(id, reference_code, status, slot_id, parking_slots(code), vehicles(registration_number))',
        orderBy: 'requested_at',
        descending: false,
        equals: {'status': 'waiting', 'facility_id': facilityId},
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
      final sessions = await api.activeSessions(facilityId);
      if (!mounted || version != _loadVersion) {
        return;
      }
      final openArrivals = arrivals
          .where((row) => row['status'] == 'confirmed')
          .toList();
      final active = sessions;
      setState(() {
        _arrivals = openArrivals;
        _sessions = active;
        if (_bookingId != null &&
            !openArrivals.any((row) => row['id'] == _bookingId) &&
            !active.any((row) => row['booking_id'] == _bookingId)) {
          _bookingId = null;
          _sessionId = null;
        }
        _bookingId ??= openArrivals.isEmpty
            ? null
            : '${openArrivals.first['id']}';
        _loading = false;
        _loadError = null;
      });
    } catch (error) {
      if (mounted && version == _loadVersion) {
        setState(() {
          _loading = false;
          _loadError = error is ApiException
              ? error.message
              : 'The gate queue could not be loaded.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(liveRevisionProvider, (previous, next) {
      _load();
    });
    final facilities = ref.watch(staffFacilitiesProvider);
    final facility = ref.watch(staffYardFacilityProvider);
    final live = ref.watch(supabaseLiveSyncProvider) == 'subscribed';
    final slotState = facility == null
        ? null
        : ref.watch(facilitySlotsProvider(facility.id));
    final slots = slotState?.valueOrNull ?? const <ParkingSlot>[];
    final arrival =
        _arrivals.where((row) => row['id'] == _bookingId).firstOrNull ??
        (_arrivals.isEmpty ? null : _arrivals.first);
    final session = _sessionFor(arrival);
    final phase = session == null ? 'waiting' : '${session['phase']}';
    final paid = _paid(session);
    final slotId = '${session?['slot_id'] ?? arrival?['slot_id'] ?? ''}';
    final code = _code(session) ?? _code(arrival) ?? 'the bay';
    final plate = _plate(arrival);
    final motion = _motion(phase);
    final free = slots.where(slotCanBeReserved).length;
    final occupied = slots
        .where((slot) => slot.occupancy == OccupancyStatus.occupied)
        .length;
    final reserved = slots
        .where(
          (slot) =>
              slot.occupancy != OccupancyStatus.occupied &&
              slot.reservationStatus.name == 'reserved',
        )
        .length;

    final gate = _ConsolePanel(
      title: 'Gate operations',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_loading) const LinearProgressIndicator(),
          if (_loadError != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_loadError!),
              trailing: TextButton(
                onPressed: _load,
                child: const Text('Retry'),
              ),
            ),
          Text(
            _loading && _arrivals.isEmpty
                ? 'Loading the gate queue…'
                : _headline(arrival, phase, paid, code),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          if (!_loading && _loadError == null)
            Text(
              _detail(arrival, phase, paid, code, plate),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(
              _error!,
              style: const TextStyle(
                color: AppColors.occupied,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (slots.isNotEmpty)
            DriverVisitMap(
              slots: slots,
              slotId: slotId.isEmpty ? null : slotId,
              reservedSlotIds: {
                for (final slot in slots)
                  if (slot.reservationStatus.name == 'reserved') slot.id,
              },
              motion: slotId.isEmpty ? VisitMotion.gone : motion,
              fleet: _otherVehicles(slots, slotId),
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
          if (arrival != null || session != null)
            PrimaryButton(
              label: _busy ? 'Working' : _action(phase, paid),
              icon: phase == 'parked' && paid ? Icons.logout : Icons.sensors,
              onPressed:
                  _busy ||
                      phase == 'arriving' ||
                      phase == 'exiting' ||
                      (phase == 'parked' && !paid)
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
          if (phase == 'arriving' || phase == 'exiting') ...[
            const SizedBox(height: 8),
            const Text(
              'The yard simulation drives the vehicle and its bay sensor records the change. Keep the yard open.',
            ),
          ],
          if (_arrivals.isNotEmpty &&
              (_arrivals.length > 1 || session != null)) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final row in _arrivals)
                  ChoiceChip(
                    label: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width - 80,
                      ),
                      child: Text(
                        '${row['reference_code']} ${_code(row) ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    selected: session == null && row['id'] == arrival?['id'],
                    onSelected: (_) => setState(() {
                      _bookingId = '${row['id']}';
                      _sessionId = null;
                    }),
                  ),
              ],
            ),
          ],
          if (_sessions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => context.go(RoutePaths.operatorActiveSessions),
                icon: const Icon(Icons.directions_car_outlined),
                label: Text('View all active visits (${_sessions.length})'),
              ),
            ),
          ],
        ],
      ),
    );
    final reservations = _ConsolePanel(
      title: 'Recent reservations',
      action: TextButton(
        onPressed: () => context.go(RoutePaths.operatorPendingArrivals),
        child: const Text('Pending arrivals'),
      ),
      child: const OperatorBookingFeed(limit: 6),
    );
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Menu',
          onPressed: () =>
              ShellMenu.openOf(context, fallback: openOperatorMenu),
          icon: const Icon(Icons.menu),
        ),
        title: const Text('Operator console'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () async {
              await ref.read(authSessionControllerProvider.notifier).logout();
              if (context.mounted) context.go(RoutePaths.adminLogin);
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final wide = constraints.maxWidth >= 850;
          final available = facilities.valueOrNull ?? [];
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1400),
              child: ListView(
                padding: EdgeInsets.all(wide ? AppSpacing.lg : AppSpacing.md),
                children: [
                  _ConsolePanel(
                    title: 'Yard overview',
                    action: StatusBadge(
                      label: live ? 'Live' : 'Reconnecting',
                      color: live ? AppColors.available : AppColors.reserved,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (available.length > 1)
                          DropdownButton<String>(
                            value: facility?.id,
                            isExpanded: true,
                            items: [
                              for (final yard in available)
                                DropdownMenuItem(
                                  value: yard.id,
                                  child: Text(yard.name),
                                ),
                            ],
                            onChanged: _busy
                                ? null
                                : (id) =>
                                      ref
                                              .read(
                                                staffSelectedFacilityIdProvider
                                                    .notifier,
                                              )
                                              .state =
                                          id,
                          )
                        else if (facility != null)
                          Text(
                            facility.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        if (facilities.hasError)
                          TextButton(
                            onPressed: () =>
                                ref.invalidate(staffFacilitiesProvider),
                            child: const Text(
                              'Could not load assigned facilities · Retry',
                            ),
                          )
                        else if (facility == null && !facilities.isLoading)
                          const Text(
                            'No active facility is assigned to this account.',
                          ),
                        if ((facilities.isLoading && facility == null) ||
                            (slotState?.isLoading == true && slots.isEmpty))
                          const LinearProgressIndicator(),
                        if (slotState?.hasError == true && facility != null)
                          TextButton(
                            onPressed: () => ref.invalidate(
                              facilitySlotsProvider(facility.id),
                            ),
                            child: const Text('Could not refresh bays · Retry'),
                          ),
                        if (slotState?.hasValue == true) ...[
                          const SizedBox(height: 12),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final columns = constraints.maxWidth >= 570
                                  ? 4
                                  : 2;
                              return Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: [
                                  for (final (label, count, color) in [
                                    ('Free', free, AppColors.available),
                                    ('Reserved', reserved, AppColors.reserved),
                                    ('Occupied', occupied, AppColors.occupied),
                                    (
                                      'Unavailable',
                                      slots.length - free - reserved - occupied,
                                      AppColors.offline,
                                    ),
                                  ])
                                    SizedBox(
                                      width:
                                          (constraints.maxWidth -
                                              10 * (columns - 1)) /
                                          columns,
                                      child: _YardMetric(
                                        label: label,
                                        count: count,
                                        color: color,
                                      ),
                                    ),
                                ],
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: facility == null ? reservations : gate,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          flex: 2,
                          child: facility == null
                              ? const SizedBox.shrink()
                              : reservations,
                        ),
                      ],
                    )
                  else ...[
                    if (facility != null) ...[gate, const SizedBox(height: 14)],
                    reservations,
                  ],
                  const SizedBox(height: 14),
                  _ConsolePanel(
                    title: 'Recent activity',
                    action: TextButton(
                      onPressed: () =>
                          context.go(RoutePaths.operatorActivityLogs),
                      child: const Text('All logs'),
                    ),
                    child: const OperatorEventFeed(limit: 5),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Map<String, dynamic>? _sessionFor(Map<String, dynamic>? arrival) {
    if (_sessionId != null) {
      final chosen = _sessions
          .where((row) => row['id'] == _sessionId)
          .firstOrNull;
      if (chosen != null) {
        return chosen;
      }
    }
    if (arrival == null) {
      return _sessions.isEmpty ? null : _sessions.first;
    }
    return _sessions
        .where((row) => row['booking_id'] == arrival['id'])
        .firstOrNull;
  }

  List<FleetMark> _otherVehicles(
    List<ParkingSlot> slots,
    String selectedSlotId,
  ) {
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
    if (phase == 'arriving') {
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

  String _headline(
    Map<String, dynamic>? arrival,
    String phase,
    bool paid,
    String code,
  ) {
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

  String _detail(
    Map<String, dynamic>? arrival,
    String phase,
    bool paid,
    String code,
    String plate,
  ) {
    if (arrival == null && phase == 'waiting') {
      return 'No one is at the gate. A driver appears here after presenting a valid pass at the barrier.';
    }
    final refCode = arrival?['reference_code'] ?? '';
    return switch (phase) {
      'arriving' =>
        '$plate is authorized for $refCode. The vehicle is driving into $code. The bay sensor then confirms it.',
      'parked' when paid =>
        '$plate has paid. Open the exit and the vehicle drives out of $code.',
      'parked' =>
        '$plate is in $code. The exit stays closed until the driver pays.',
      'exiting' => 'The exit is open. $plate is leaving $code.',
      _ =>
        '$plate · $refCode is at the entry gate for $code. The QR pass was verified by the server. Approve to open the barrier, or reject.',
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
          for (final reason in const [
            'Plate does not match the pass',
            'Vehicle refused by the operator',
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(reason),
              child: Text(reason),
            ),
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
      await const StaffOperations().rejectEntry(
        requestId: requestId,
        reason: reason,
      );
      if (!mounted) return;
      ref.read(liveRevisionProvider.notifier).bump();
      _bookingId = null;
      await _load();
    } catch (error) {
      if (mounted) {
        setState(() => _error = _requestError(error));
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _act(
    Map<String, dynamic>? arrival,
    Map<String, dynamic>? session,
    String phase,
    bool paid,
  ) async {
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
            _busy = false;
          });
          ref.read(liveRevisionProvider.notifier).bump();
          await _load();
        }
      } catch (error) {
        if (mounted) {
          setState(() {
            _error = _requestError(error);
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
      final result = await ref
          .read(parkingLifecycleApiProvider)
          .staffOpenEntry('${arrival['id']}');
      if (!mounted) return;
      ref.read(liveRevisionProvider.notifier).bump();
      await _load();
      if (mounted) {
        setState(() {
          _sessionId = '${result['sessionId']}';
          _busy = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = _requestError(error);
          _busy = false;
        });
      }
    }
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
      await ref
          .read(parkingLifecycleApiProvider)
          .staffCollectDemoFee(sessionId);
      await _load();
      if (mounted) {
        setState(() => _busy = false);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = _requestError(error);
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
      _error = null;
    });
    ref.invalidate(facilitySlotsProvider);
  }

  String _requestError(Object error) => error is ApiException
      ? error.message
      : 'The request could not be verified. Refresh the queue before retrying.';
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
      if (!slotCanBeReserved(slot)) {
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
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = error is ApiException
              ? error.message
              : 'The entry could not be verified. Check the gate queue before retrying.',
        );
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
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use this when the plate is not registered. The vehicle is admitted and drives to the bay.',
          ),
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
            initialValue: bays.any((item) => item.id == _slotId)
                ? _slotId
                : null,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Free bay'),
            items: [
              for (final bay in bays)
                DropdownMenuItem(value: bay.id, child: Text(bay.code)),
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
            Text(
              _message!,
              style: const TextStyle(
                color: AppColors.occupied,
                fontWeight: FontWeight.w700,
              ),
            ),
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

class _ConsolePanel extends StatelessWidget {
  const _ConsolePanel({required this.title, required this.child, this.action});

  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 12,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(title, style: theme.textTheme.titleLarge),
                ?action,
              ],
            ),
            const Divider(height: 22),
            child,
          ],
        ),
      ),
    );
  }
}

class _YardMetric extends StatelessWidget {
  const _YardMetric({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.all(color: color.withValues(alpha: .38)),
        color: color.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              layoutBuilder: (current, previous) => Stack(
                alignment: AlignmentDirectional.centerStart,
                children: [...previous, ?current],
              ),
              child: Text(
                '$count',
                key: ValueKey(count),
                style: theme.textTheme.headlineSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
