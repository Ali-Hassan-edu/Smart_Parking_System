import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/sessions/presentation/providers/driver_visit_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/tickets/presentation/providers/parking_ticket_provider.dart';
import 'package:smartpark/features/sessions/presentation/widgets/driver_visit_progress.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/motion/screen_entrance.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class DriverHomeScreen extends ConsumerStatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  ConsumerState<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends ConsumerState<DriverHomeScreen> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = session?.fullName.trim().isNotEmpty == true
        ? session!.fullName.trim()
        : 'Driver';
    final facilities = ref.watch(facilitiesProvider);
    final bookingState = ref.watch(myBookingsProvider);
    final vehicleState = ref.watch(myVehiclesProvider);
    final parkingState = ref.watch(activeParkingSessionProvider);
    final bookings = bookingState.valueOrNull ?? const <Booking>[];
    final vehicles = vehicleState.valueOrNull ?? const <Vehicle>[];
    final parking = parkingState.valueOrNull;
    final active = bookings
        .where(
          (item) =>
              item.status == BookingStatus.confirmed ||
              item.status == BookingStatus.checkedIn,
        )
        .toList();
    final booking = _bookingFor(active, parking);
    final facility =
        facilities.valueOrNull
            ?.where((item) => item.id == booking?.facilityId)
            .firstOrNull ??
        facilities.valueOrNull?.where((item) => item.isActive).firstOrNull;
    final slotState = facility == null
        ? null
        : ref.watch(facilitySlotsProvider(facility.id));
    final slots = [...?slotState?.valueOrNull]
      ..sort((a, b) => a.code.compareTo(b.code));
    final loading = [
      facilities,
      bookingState,
      vehicleState,
      parkingState,
      ?slotState,
    ].any((value) => value.isLoading && !value.hasValue);
    final failed = [
      facilities,
      bookingState,
      vehicleState,
      parkingState,
      ?slotState,
    ].any((value) => value.hasError);
    final requestState = booking?.status == BookingStatus.confirmed
        ? ref.watch(latestEntryRequestProvider(booking!.id))
        : null;
    final request = requestState?.valueOrNull;
    var phase =
        parking?['phase'] as String? ??
        (booking?.status == BookingStatus.checkedIn ? 'unknown' : 'confirmed');
    if (phase == 'confirmed' && request?['status'] == 'waiting') {
      phase = 'at_gate';
    }
    final refused = phase == 'confirmed' && request?['status'] == 'rejected'
        ? '${request?['reason'] ?? ''}'
        : null;
    final paid = parking?['paymentStatus']?.toString() == 'paid';
    final sessionId = parking?['sessionId'] as String?;
    final stage = DriverVisitStage.fromPhase(phase, paid: paid);
    final slot = slots.where((item) => item.id == booking?.slotId).firstOrNull;
    final visitBay = parking?['slotCode'] as String? ?? slot?.code;
    final hasVisit = sessionId != null || booking != null;
    final needsVehicle = !hasVisit && vehicleState.hasValue && vehicles.isEmpty;
    final latestCompletedVisit = !hasVisit && parkingState.hasValue
        ? ref
              .watch(parkingHistoryItemsProvider)
              .valueOrNull
              ?.where((item) => item['receiptId'] is String)
              .firstOrNull
        : null;
    final latestReceipt = latestCompletedVisit?['receiptId'] as String?;
    final facilityId = facility?.id;
    final now = DateTime.now();
    final ownBayIds = {
      for (final item in active)
        if (item.status == BookingStatus.checkedIn ||
            (item.scheduledStart.isBefore(
                  now.add(const Duration(minutes: 15)),
                ) &&
                item.scheduledStart
                    .add(const Duration(minutes: 15))
                    .isAfter(now) &&
                item.scheduledEnd.isAfter(now)))
          item.slotId,
    };
    final free = slots.where((item) => _statusOf(item) == 'Free').length;
    final reserved = slots
        .where((item) => _statusOf(item) == 'Reserved')
        .length;
    final occupied = slots
        .where((item) => _statusOf(item) == 'Occupied')
        .length;
    final headline = _headline(hasVisit, visitBay, phase, paid, needsVehicle);
    final showStatus =
        parkingState.hasValue && (sessionId != null || bookingState.hasValue);
    final isRefreshing =
        parkingState.isLoading || requestState?.isLoading == true;

    return Scaffold(
      appBar: AppBar(
        leading: const DriverMenuButton(),
        title: const Text('Parking bays'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, Color(0xFF104B50)],
                  ),
                ),
                child: ScreenEntrance(
                  token: '$phase-${booking?.id}-$loading',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parking?['facilityName'] as String? ??
                            facility?.name ??
                            'SmartPark',
                        style: const TextStyle(
                          color: AppColors.secondaryContainer,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Hello, $name',
                        style: const TextStyle(color: Colors.white),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        showStatus
                            ? headline
                            : (failed
                                  ? 'Parking status unavailable'
                                  : 'Loading your parking'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      if (showStatus && !hasVisit) ...[
                        const SizedBox(height: 8),
                        Text(
                          needsVehicle
                              ? 'A vehicle is required before a bay can be booked.'
                              : 'Green bays are free. Tap a bay to choose your arrival time.',
                          style: const TextStyle(
                            color: Colors.white,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (failed || requestState?.hasError == true)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Some parking details could not be refreshed.',
                  ),
                  trailing: TextButton(
                    onPressed: () {
                      ref.invalidate(facilitiesProvider);
                      _refreshVisit(booking?.id);
                      ref.invalidate(myVehiclesProvider);
                      if (facilityId != null) {
                        ref.invalidate(facilitySlotsProvider(facilityId));
                      }
                    },
                    child: const Text('Retry'),
                  ),
                ),
              if (booking != null && phase == 'confirmed') ...[
                const SizedBox(height: 8),
                Text(
                  'Arrive ${DateTimeUtils.formatDate(booking.scheduledStart)} at ${DateTimeUtils.formatTime(booking.scheduledStart)}.',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
              if (refused != null) ...[
                const SizedBox(height: 8),
                Text(
                  'The gate operator refused entry${refused.isEmpty ? '' : ': $refused'}. Speak to the operator, then present the pass again.',
                  style: const TextStyle(
                    color: AppColors.occupied,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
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
              if (showStatus && hasVisit) ...[
                DriverVisitProgress(stage: stage),
                const SizedBox(height: 8),
                if (stage == DriverVisitStage.reserved)
                  PrimaryButton(
                    label: _busy ? 'Presenting pass…' : 'Present gate pass',
                    icon: Icons.login,
                    isLoading: _busy,
                    onPressed:
                        _busy ||
                            isRefreshing ||
                            parkingState.hasError ||
                            requestState?.hasError == true ||
                            booking == null
                        ? null
                        : () => _arrive(booking.id),
                  ),
                if (sessionId != null) ...[
                  if (stage == DriverVisitStage.parked)
                    PrimaryButton(
                      label: 'Review fee and pay',
                      icon: Icons.payments_outlined,
                      onPressed: _busy || isRefreshing || parkingState.hasError
                          ? null
                          : () => context.push(
                              RoutePaths.checkout.replaceFirst(
                                ':sessionId',
                                sessionId,
                              ),
                            ),
                    ),
                  if (stage == DriverVisitStage.paid)
                    PrimaryButton(
                      label: _busy ? 'Requesting exit…' : 'Leave parking',
                      icon: Icons.logout,
                      isLoading: _busy,
                      onPressed: _busy || isRefreshing || parkingState.hasError
                          ? null
                          : () => _depart(sessionId),
                    ),
                  OutlinedButton(
                    onPressed: _busy ? null : () => _openVisit(sessionId),
                    child: const Text('View visit status'),
                  ),
                ],
                if (stage == DriverVisitStage.atGate ||
                    stage == DriverVisitStage.arriving ||
                    stage == DriverVisitStage.exiting ||
                    stage == DriverVisitStage.unknown)
                  TextButton.icon(
                    onPressed: _busy || isRefreshing
                        ? null
                        : () => _refreshVisit(booking?.id),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh visit status'),
                  ),
                if (booking != null && stage == DriverVisitStage.reserved)
                  TextButton(
                    onPressed: _busy ? null : () => _cancel(booking.id),
                    child: const Text('Cancel this booking'),
                  ),
                if (active.length > 1)
                  TextButton(
                    onPressed: () => context.go(RoutePaths.myBookings),
                    child: Text('View all ${active.length} bookings'),
                  ),
                const SizedBox(height: 8),
              ] else if (showStatus) ...[
                if (needsVehicle)
                  PrimaryButton(
                    label: 'Add a vehicle',
                    icon: Icons.directions_car_filled,
                    onPressed: _busy
                        ? null
                        : () => context.go(RoutePaths.addVehicle),
                  ),
                if (latestReceipt != null)
                  OutlinedButton.icon(
                    onPressed: () => context.push(
                      RoutePaths.parkingReceipt.replaceFirst(
                        ':receiptId',
                        latestReceipt,
                      ),
                    ),
                    icon: const Icon(Icons.receipt_long_outlined),
                    label: const Text('View latest parking receipt'),
                  ),
                TextButton(
                  onPressed: () => context.push(RoutePaths.parkingHistory),
                  child: const Text('Parking history'),
                ),
                const SizedBox(height: 8),
              ],
              if (loading) const LinearProgressIndicator(),
              if (!loading && !failed && facility == null)
                const Text('No active parking facility is available.'),
              const SizedBox(height: 12),
              Row(
                children: [
                  _Count(
                    label: 'Free',
                    count: free,
                    color: AppColors.available,
                  ),
                  const SizedBox(width: 8),
                  _Count(
                    label: 'Reserved',
                    count: reserved,
                    color: AppColors.reserved,
                  ),
                  const SizedBox(width: 8),
                  _Count(
                    label: 'Occupied',
                    count: occupied,
                    color: AppColors.occupied,
                  ),
                ],
              ),
              if (facility != null) ...[
                const SizedBox(height: 16),
                Text(
                  'Choose a parking bay',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                const Text(
                  'Choose a bay on the board, or let SmartPark assign bays to your vehicles.',
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: _busy || failed || loading || slots.isEmpty
                          ? null
                          : () => _openReservation(facility.id),
                      icon: const Icon(Icons.add),
                      label: const Text('Reserve bays'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => context.push(
                        RoutePaths.liveParkingMap.replaceFirst(
                          ':facilityId',
                          facility.id,
                        ),
                      ),
                      icon: const Icon(Icons.map_outlined),
                      label: const Text('View map'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (!loading && !failed && slots.isEmpty)
                  const Text('No bays are published for this location.'),
                LayoutBuilder(
                  builder: (context, constraints) => GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: slots.length,
                    findChildIndexCallback: (key) {
                      final index = slots.indexWhere(
                        (slot) => slot.id == (key as ValueKey<String>).value,
                      );
                      return index < 0 ? null : index;
                    },
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: constraints.maxWidth >= 760
                          ? 4
                          : constraints.maxWidth >= 520
                          ? 3
                          : 2,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent:
                          94.0 +
                          (MediaQuery.textScalerOf(context).scale(16) - 16)
                                  .clamp(0, 100)
                                  .toDouble() *
                              2,
                    ),
                    itemBuilder: (context, index) {
                      final item = slots[index];
                      final status = _statusOf(item);
                      final yours = ownBayIds.contains(item.id);
                      return _BayChoice(
                        key: ValueKey(item.id),
                        code: item.code,
                        status: yours && status == 'Reserved'
                            ? 'Your bay'
                            : status,
                        color: _statusColor(status),
                        typeIcon: item.type == SlotType.motorcycle
                            ? Icons.two_wheeler
                            : item.type == SlotType.ev
                            ? Icons.ev_station
                            : Icons.directions_car_outlined,
                        onTap: status == 'Free' && !_busy && !failed && !loading
                            ? () => _openReservation(
                                item.facilityId,
                                slotId: item.id,
                              )
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Booking? _bookingFor(List<Booking> active, Map<String, dynamic>? parking) {
    final bookingId = parking?['bookingId']?.toString();
    if (bookingId != null) {
      final match = active.where((item) => item.id == bookingId).firstOrNull;
      if (match != null) {
        return match;
      }
    }
    return active.isEmpty ? null : active.first;
  }

  String _headline(
    bool hasVisit,
    String? code,
    String phase,
    bool paid,
    bool noVehicle,
  ) {
    if (noVehicle) {
      return 'Add your vehicle';
    }
    if (!hasVisit) {
      return 'Find your parking bay';
    }
    final bay = code ?? 'your bay';
    return switch (phase) {
      'at_gate' => 'Waiting at the gate',
      'arriving' => 'Entry approved for $bay',
      'parked' when paid => 'Ready to leave $bay',
      'parked' => 'Parked in $bay',
      'exiting' => 'Leaving $bay',
      'unknown' => 'Checking your visit',
      _ => '$bay is reserved',
    };
  }

  void _openVisit(String id) =>
      context.push(RoutePaths.activeSession.replaceFirst(':sessionId', id));

  void _refreshVisit(String? bookingId) {
    if (bookingId != null) {
      ref.invalidate(latestEntryRequestProvider(bookingId));
    }
    ref.invalidate(activeParkingSessionProvider);
    ref.invalidate(myBookingsProvider);
    ref.invalidate(parkingHistoryItemsProvider);
  }

  Future<void> _arrive(String bookingId) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final ticket = await ref.read(ticketProvider(bookingId).future);
      if (!mounted) return;
      await ref.read(parkingLifecycleApiProvider).presentOwnTicket(ticket.code);
      if (!mounted) return;
      _refreshVisit(bookingId);
      ref.invalidate(facilitySlotsProvider);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'Could not verify the gate request. Refresh the visit before retrying.',
        );
        _refreshVisit(bookingId);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _depart(String sessionId) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(requestDriverExitProvider)(sessionId);
      if (mounted) _openVisit(sessionId);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is ApiException
              ? error.message
              : 'Could not verify the exit request. Refresh the visit before retrying.',
        );
        ref.invalidate(activeParkingSessionProvider);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openReservation(String facilityId, {String? slotId}) {
    context.push(
      Uri(
        path: RoutePaths.createBooking,
        queryParameters: {
          'facilityId': facilityId,
          'slotId': ?slotId,
          'arrival': 'now',
        },
      ).toString(),
    );
  }

  String _statusOf(ParkingSlot slot) {
    if (slot.occupancy == OccupancyStatus.occupied) {
      return 'Occupied';
    }
    if (slot.reservationStatus.name == 'reserved') {
      return 'Reserved';
    }
    if (slotCanBeReserved(slot)) {
      return 'Free';
    }
    return 'Closed';
  }

  Color _statusColor(String status) {
    return switch (status) {
      'Occupied' => AppColors.occupied,
      'Reserved' => AppColors.reserved,
      'Closed' => AppColors.offline,
      _ => AppColors.available,
    };
  }

  Future<void> _cancel(String bookingId) async {
    try {
      await ref.read(cancelBookingProvider).call(bookingId);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    }
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.label, required this.count, required this.color});

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color, width: 1.5),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BayChoice extends StatelessWidget {
  const _BayChoice({
    required this.code,
    required this.status,
    required this.color,
    required this.typeIcon,
    required this.onTap,
    super.key,
  });

  final String code;
  final String status;
  final Color color;
  final IconData typeIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color.withValues(alpha: 0.06),
            border: Border.all(color: color.withValues(alpha: .6)),
          ),
          child: Row(
            children: [
              Icon(
                typeIcon,
                color: Theme.of(context).colorScheme.onSurface,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      code,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    StatusBadge(label: status, color: color),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
