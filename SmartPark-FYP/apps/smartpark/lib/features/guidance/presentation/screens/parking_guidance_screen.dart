import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/features/guidance/presentation/widgets/driver_visit_map.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingGuidanceScreen extends ConsumerStatefulWidget {
  const ParkingGuidanceScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  ConsumerState<ParkingGuidanceScreen> createState() => _ParkingGuidanceScreenState();
}

class _ParkingGuidanceScreenState extends ConsumerState<ParkingGuidanceScreen> {
  Future<Map<String, dynamic>>? _booking;
  VisitMotion? _hold;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final id = widget.bookingId;
    if (id != null && id.isNotEmpty) {
      _booking = _load(id);
    }
  }

  Future<Map<String, dynamic>> _load(String id) {
    return SupabaseGateway.guard(() async {
      final row = await SupabaseGateway.requireClient()
          .from('bookings')
          .select('id, reference_code, status, scheduled_arrival_at, scheduled_departure_at, facility_id, slot_id')
          .eq('id', id)
          .single();
      return Map<String, dynamic>.from(row);
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(activeParkingSessionProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Live vehicle')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _booking,
        builder: (context, bookingSnap) {
          if (widget.bookingId == null || widget.bookingId!.isEmpty) {
            return const Center(child: Text('Open this from a confirmed booking.'));
          }
          if (bookingSnap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (bookingSnap.hasError || bookingSnap.data == null) {
            final error = bookingSnap.error;
            return Center(child: Text(error is ApiException ? error.message : 'Booking not found.'));
          }
          final booking = bookingSnap.data!;
          final facilityId = '${booking['facility_id']}';
          final slots = ref.watch(facilitySlotsProvider(facilityId));
          final facility = ref.watch(facilitiesProvider).asData?.value.where((item) => item.id == facilityId).firstOrNull;
          return slots.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(child: Text('$error')),
            data: (items) {
              final phase = _phaseFor(session.asData?.value, '${booking['id']}');
              final paid = '${session.asData?.value?['paymentStatus']}' == 'paid';
              final target = items.where((slot) => slot.id == booking['slot_id']).firstOrNull;
              final motion = _motion(phase);
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(
                    _status(phase, paid, target?.code),
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 24, color: AppColors.primary, height: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Text('${facility?.name ?? 'Parking'} · ${booking['reference_code']}'),
                  const SizedBox(height: 16),
                  DriverVisitMap(
                    slots: items,
                    slotId: '${booking['slot_id']}',
                    reservedSlotIds: {'${booking['slot_id']}'},
                    motion: motion,
                    onFinished: () => _onMotionFinished('${session.asData?.value?['sessionId']}', phase),
                  ),
                  const SizedBox(height: 16),
                  if (phase == 'confirmed' && '${booking['status']}' == 'confirmed') ...[
                    PrimaryButton(
                      label: 'I\'m here',
                      icon: Icons.login,
                      onPressed: _busy ? null : () => _arrive('${booking['id']}'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : () => _cancel('${booking['id']}'),
                      child: const Text('Cancel this booking'),
                    ),
                  ],
                  if (phase == 'parked' && !paid)
                    PrimaryButton(
                      label: 'Pay the fee',
                      icon: Icons.payments_outlined,
                      onPressed: () => context.go(
                        RoutePaths.checkout.replaceFirst(
                          ':sessionId',
                          '${session.asData?.value?['sessionId']}',
                        ),
                      ),
                    ),
                  if (paid && (phase == 'parked' || phase == 'exiting'))
                    PrimaryButton(
                      label: _hold == VisitMotion.drivingOut ? 'Leaving' : 'Leave parking',
                      icon: Icons.logout,
                      onPressed: _busy
                          ? null
                          : () => setState(() {
                              _hold = VisitMotion.drivingOut;
                              _busy = true;
                            }),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _arrive(String bookingId) async {
    final token = await const SecureStorageService().read(BookingRemoteDataSource.ticketKey(bookingId));
    if (!mounted) {
      return;
    }
    if (token == null || token.isEmpty) {
      _tell('The gate pass for this booking is not on this phone.');
      return;
    }
    try {
      await ref.read(parkingLifecycleApiProvider).presentOwnTicket(token);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      if (mounted) {
        setState(() => _hold = VisitMotion.drivingIn);
      }
    } on ApiException catch (error) {
      _tell(error.message);
    }
  }

  Future<void> _park(String sessionId) async {
    if (sessionId.isEmpty || sessionId == 'null') {
      _tell('The visit is not active yet.');
      return;
    }
    try {
      await ref.read(parkingLifecycleApiProvider).parkOwnVehicle(sessionId);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(facilitySlotsProvider);
    } on ApiException catch (error) {
      _tell(error.message);
    }
  }

  Future<void> _leave(String sessionId) async {
    if (sessionId.isEmpty || sessionId == 'null') {
      if (mounted) {
        setState(() {
          _busy = false;
          _hold = null;
        });
      }
      _tell('The visit is not active yet.');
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
        context.go(RoutePaths.driverHome);
        return;
      }
      context.go(RoutePaths.parkingReceipt.replaceFirst(':receiptId', '$receiptId'));
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _busy = false;
          _hold = null;
        });
      }
      _tell(error.message);
    }
  }

  Future<void> _cancel(String bookingId) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Cancel reservation?', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const Text('The bay is released when the server accepts the cancellation.'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep it'))),
                const SizedBox(width: 8),
                Expanded(child: FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Cancel it'))),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(cancelBookingProvider).call(bookingId);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      if (mounted) {
        context.go(RoutePaths.driverHome);
      }
    } on ApiException catch (error) {
      _tell(error.message);
    }
  }

  void _tell(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  VisitMotion _motion(String phase) {
    if (_hold == VisitMotion.drivingOut) {
      return VisitMotion.drivingOut;
    }
    if (_hold == VisitMotion.drivingIn) {
      return VisitMotion.drivingIn;
    }
    if (_hold == VisitMotion.parked && phase != 'parked' && phase != 'exiting') {
      return VisitMotion.parked;
    }
    return switch (phase) {
      'arriving' => VisitMotion.drivingIn,
      'parked' => VisitMotion.parked,
      'exiting' => VisitMotion.drivingOut,
      _ => VisitMotion.waiting,
    };
  }

  Future<void> _onMotionFinished(String sessionId, String phase) async {
    var id = sessionId;
    if (id.isEmpty || id == 'null') {
      final parking = await ref.read(activeParkingSessionProvider.future);
      id = parking?['sessionId']?.toString() ?? '';
    }
    if (_hold == VisitMotion.drivingOut || phase == 'exiting') {
      await _leave(id);
      return;
    }
    if (_hold == VisitMotion.drivingIn || phase == 'arriving') {
      if (mounted) {
        setState(() => _hold = VisitMotion.parked);
      }
      await _park(id);
    }
  }

  String _phaseFor(Map<String, dynamic>? session, String bookingId) {
    if (session == null || '${session['bookingId']}' != bookingId) {
      return 'confirmed';
    }
    return '${session['phase']}';
  }

  String _status(String phase, bool paid, String? code) {
    final bay = code ?? 'your bay';
    return switch (phase) {
      'arriving' => 'Driving to $bay',
      'parked' when paid => 'Ready to leave $bay',
      'parked' => 'Parked at $bay',
      'exiting' => 'Leaving $bay',
      'completed' => 'Parking completed',
      _ => 'Bay $bay is yours',
    };
  }

}
