import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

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
    final name = session?.fullName.trim().isNotEmpty == true ? session!.fullName.trim() : 'Driver';
    final facility = ref.watch(facilitiesProvider).asData?.value.where((item) => item.isActive).firstOrNull;
    final bookings = ref.watch(myBookingsProvider).asData?.value ?? const <Booking>[];
    final vehicles = ref.watch(myVehiclesProvider).asData?.value ?? const [];
    final parking = ref.watch(activeParkingSessionProvider).asData?.value;
    final slots = facility == null
        ? const <ParkingSlot>[]
        : ref.watch(facilitySlotsProvider(facility.id)).asData?.value ?? const <ParkingSlot>[];
    final active = bookings
        .where((item) => item.status == BookingStatus.confirmed || item.status == BookingStatus.checkedIn)
        .toList();
    final booking = _bookingFor(active, parking);
    final request = booking == null ? null : ref.watch(latestEntryRequestProvider(booking.id)).asData?.value;
    var phase = _phase(parking, booking);
    if (phase == 'confirmed' && request?['status'] == 'waiting') {
      phase = 'at_gate';
    }
    final refused = phase == 'confirmed' && request?['status'] == 'rejected' ? '${request?['reason'] ?? ''}' : null;
    final paid = parking?['paymentStatus']?.toString() == 'paid';
    final slot = slots.where((item) => item.id == booking?.slotId).firstOrNull;
    final facilityId = facility?.id;
    final reservedIds = {
      for (final item in active) item.slotId,
    };
    final free = slots.where((item) => _statusOf(item, reservedIds) == 'Free').length;
    final reserved = slots.where((item) => _statusOf(item, reservedIds) == 'Reserved').length;
    final occupied = slots.where((item) => _statusOf(item, reservedIds) == 'Occupied').length;
    final headline = _headline(booking, slot?.code, phase, paid, vehicles.isEmpty);
    final detail = _detail(booking, slot?.code, phase, paid, vehicles.isEmpty);
    final showAction = vehicles.isEmpty || booking != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const DriverMenuButton(),
        title: const Text('Parking bays'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.secondaryText)),
          const SizedBox(height: 6),
          Text(headline, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary, height: 1.2)),
          const SizedBox(height: 8),
          Text(detail, style: const TextStyle(fontSize: 16, color: AppColors.onSurface, height: 1.35)),
          if (booking != null && phase == 'confirmed') ...[
            const SizedBox(height: 8),
            Text(
              'Arrive ${DateTimeUtils.formatDate(booking.scheduledStart)} at ${DateTimeUtils.formatTime(booking.scheduledStart)}.',
              style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
            ),
          ],
          if (refused != null) ...[
            const SizedBox(height: 8),
            Text(
              'The gate operator refused entry${refused.isEmpty ? '' : ': $refused'}. Speak to the operator, then present the pass again.',
              style: const TextStyle(color: AppColors.occupied, fontWeight: FontWeight.w700),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: AppColors.occupied, fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 12),
          if (facility == null) const LinearProgressIndicator(),
          const SizedBox(height: 12),
          Row(
            children: [
              _Count(label: 'Free', count: free, color: AppColors.available),
              const SizedBox(width: 8),
              _Count(label: 'Reserved', count: reserved, color: AppColors.reserved),
              const SizedBox(width: 8),
              _Count(label: 'Occupied', count: occupied, color: AppColors.occupied),
            ],
          ),
          const SizedBox(height: 12),
          if (showAction)
            PrimaryButton(
              label: _buttonLabel(booking, slot?.code, phase, paid, vehicles.isEmpty),
              icon: _buttonIcon(booking, phase, paid, vehicles.isEmpty),
              onPressed: _busy || facilityId == null || phase == 'arriving' || phase == 'at_gate' || phase == 'exiting'
                  ? null
                  : () => _act(facilityId, booking, parking, phase, paid, vehicles.isEmpty),
            ),
          if (booking != null && phase == 'confirmed')
            TextButton(
              onPressed: _busy ? null : () => _cancel(booking.id),
              child: const Text('Cancel this booking'),
            ),
          if (facility != null) ...[
            const SizedBox(height: 16),
            const Text('All bays', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.primary)),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: slots.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.7,
              ),
              itemBuilder: (context, index) {
                final item = slots[index];
                final status = _statusOf(item, reservedIds);
                final yours = booking?.slotId == item.id;
                return _BayChoice(
                  code: item.code,
                  status: yours && status == 'Reserved' ? 'Your bay' : status,
                  color: _statusColor(status),
                  onTap: status == 'Free' && booking == null && vehicles.isNotEmpty && !_busy
                      ? () => _bookSlot(item)
                      : null,
                );
              },
            ),
          ],
        ],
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

  String _phase(Map<String, dynamic>? parking, Booking? booking) {
    if (parking == null || booking == null || '${parking['bookingId']}' != booking.id) {
      return 'confirmed';
    }
    return '${parking['phase']}';
  }

  String _headline(Booking? booking, String? code, String phase, bool paid, bool noVehicle) {
    if (noVehicle) {
      return 'Add your vehicle';
    }
    if (booking == null) {
      return 'Step 1 · Choose a bay';
    }
    final bay = code ?? 'your bay';
    return switch (phase) {
      'at_gate' => 'Step 3 · Waiting at the gate',
      'arriving' => 'Step 3 · Authorized for $bay',
      'parked' when paid => 'Step 5 · Leave $bay',
      'parked' => 'Step 4 · Pay the fee',
      'exiting' => 'Step 5 · Leaving $bay',
      _ => 'Step 2 · You reserved $bay',
    };
  }

  String _detail(Booking? booking, String? code, String phase, bool paid, bool noVehicle) {
    if (noVehicle) {
      return 'A vehicle is required before a bay can be booked.';
    }
    if (booking == null) {
      return 'Every bay is listed below. Green is free, amber is reserved, red is occupied. Tap a free bay to reserve it.';
    }
    final bay = code ?? 'the assigned bay';
    return switch (phase) {
      'at_gate' => 'Your QR pass was verified. The gate operator is checking the vehicle and will open the barrier.',
      'arriving' => 'Entry approved. Drive to $bay. The bay sensor confirms when you are parked.',
      'parked' when paid => 'The fee is paid. Tap Leave parking and drive to the exit gate.',
      'parked' => 'The bay sensor confirmed the vehicle in $bay. Pay the fee before leaving.',
      'exiting' => 'Exit authorized. The visit completes when the bay sensor reads empty. The receipt then appears in notifications and history.',
      _ => 'The bay is reserved. At the entry gate, tap I\'m here to present your QR pass. You can do this from 15 minutes before the booked arrival.',
    };
  }

  String _buttonLabel(Booking? booking, String? code, String phase, bool paid, bool noVehicle) {
    if (_busy) {
      return 'Working';
    }
    if (noVehicle) {
      return 'Add a vehicle';
    }
    if (booking == null) {
      return 'Tap a free bay';
    }
    return switch (phase) {
      'at_gate' => 'Waiting for the operator',
      'arriving' => 'Driving to the bay',
      'parked' when paid => 'Leave parking',
      'parked' => 'Pay the fee',
      'exiting' => 'Leaving',
      _ => 'I\'m here',
    };
  }

  IconData _buttonIcon(Booking? booking, String phase, bool paid, bool noVehicle) {
    if (noVehicle) {
      return Icons.directions_car_filled;
    }
    if (booking == null) {
      return Icons.local_parking;
    }
    if (phase == 'parked' && !paid) {
      return Icons.payments_outlined;
    }
    if (paid || phase == 'exiting') {
      return Icons.logout;
    }
    return Icons.login;
  }

  Future<void> _act(
    String facilityId,
    Booking? booking,
    Map<String, dynamic>? parking,
    String phase,
    bool paid,
    bool noVehicle,
  ) async {
    if (noVehicle) {
      context.go(RoutePaths.addVehicle);
      return;
    }
    if (booking == null) {
      return;
    }
    if (phase == 'confirmed') {
      await _arrive(booking.id);
      return;
    }
    if (phase == 'arriving' || phase == 'at_gate') {
      return;
    }
    if (phase == 'parked' && !paid) {
      final sessionId = parking?['sessionId']?.toString();
      if (sessionId != null && sessionId.isNotEmpty) {
        context.go(RoutePaths.checkout.replaceFirst(':sessionId', sessionId));
      }
      return;
    }
    if (paid || phase == 'exiting') {
      final sessionId = parking?['sessionId']?.toString() ?? '';
      await _depart(sessionId);
    }
  }

  Future<void> _arrive(String bookingId) async {
    final token = await const SecureStorageService().read(BookingRemoteDataSource.ticketKey(bookingId));
    if (!mounted) {
      return;
    }
    if (token == null || token.isEmpty) {
      setState(() => _error = 'The gate pass for this booking is not on this phone.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(parkingLifecycleApiProvider).presentOwnTicket(token);
      ref.invalidate(latestEntryRequestProvider(bookingId));
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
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

  Future<void> _depart(String sessionId) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    if (sessionId.isEmpty) {
      setState(() {
        _error = 'The visit is not active yet.';
        _busy = false;
      });
      return;
    }
    try {
      final result = await ref.read(parkingLifecycleApiProvider).departAfterPayment(sessionId);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      ref.invalidate(demoWalletProvider);
      final receiptId = result['receiptId'];
      if (!mounted) {
        return;
      }
      if (receiptId == null || '$receiptId'.isEmpty) {
        setState(() => _busy = false);
        return;
      }
      context.go(RoutePaths.parkingReceipt.replaceFirst(':receiptId', '$receiptId'));
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = error.message;
          _busy = false;
        });
      }
    }
  }

  bool _fits(Vehicle vehicle, ParkingSlot slot) {
    if (slot.type == SlotType.motorcycle) {
      return vehicle.type == VehicleType.motorcycle;
    }
    if (slot.type == SlotType.ev) {
      return vehicle.type == VehicleType.ev;
    }
    return vehicle.type != VehicleType.motorcycle;
  }

  Future<({DateTime arrival, DateTime departure})?> _chooseWindow(ParkingSlot slot) {
    return showModalBottomSheet<({DateTime arrival, DateTime departure})>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Reserve ${slot.code}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary)),
                const SizedBox(height: 8),
                const Text('The bay is held for 15 minutes after the arrival time you choose.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    final arrival = DateTime.now().add(const Duration(minutes: 2));
                    Navigator.pop(sheetContext, (arrival: arrival, departure: arrival.add(const Duration(hours: 1))));
                  },
                  child: const Text('Arrive now'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: sheetContext,
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 30)),
                      initialDate: DateTime.now(),
                    );
                    if (date == null || !sheetContext.mounted) {
                      return;
                    }
                    final time = await showTimePicker(context: sheetContext, initialTime: TimeOfDay.now());
                    if (time == null || !sheetContext.mounted) {
                      return;
                    }
                    final arrival = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                    if (!arrival.isAfter(DateTime.now())) {
                      setState(() => _error = 'Choose an arrival time that is still ahead.');
                      Navigator.pop(sheetContext);
                      return;
                    }
                    Navigator.pop(sheetContext, (arrival: arrival, departure: arrival.add(const Duration(hours: 1))));
                  },
                  child: const Text('Reserve a later hour'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _bookSlot(ParkingSlot slot) async {
    final vehicles = ref.read(myVehiclesProvider).asData?.value ?? const <Vehicle>[];
    if (vehicles.isEmpty) {
      setState(() => _error = 'Add a vehicle before reserving a bay.');
      return;
    }
    final matching = vehicles.where((item) => _fits(item, slot)).toList();
    if (matching.isEmpty) {
      setState(() => _error = 'None of your vehicles can use ${slot.code}.');
      return;
    }
    final vehicle = matching.where((item) => item.isDefault).firstOrNull ?? matching.first;
    final window = await _chooseWindow(slot);
    if (window == null || !mounted) {
      return;
    }
    final arrival = window.arrival;
    final departure = window.departure;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(quoteBookingProvider).create(
        BookingRequest(
          facilityId: slot.facilityId,
          slotId: slot.id,
          vehicleId: vehicle.id,
          scheduledStart: arrival,
          scheduledEnd: departure,
        ),
      );
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      if (mounted) {
        context.go(RoutePaths.reviewBooking);
      }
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

  String _statusOf(ParkingSlot slot, Set<String> reservedIds) {
    if (slot.occupancy == OccupancyStatus.occupied) {
      return 'Occupied';
    }
    if (reservedIds.contains(slot.id) || slot.reservationStatus.name == 'reserved') {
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
            Text('$count', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: color)),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label, maxLines: 1, style: TextStyle(fontWeight: FontWeight.w800, color: color)),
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
    required this.onTap,
  });

  final String code;
  final String status;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color, width: 2),
          ),
          child: Row(
            children: [
              Container(width: 8, height: 36, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(code, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.primary)),
                    Text(status, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: color)),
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
