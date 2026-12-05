import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';

enum DriverVisitStage {
  reserved,
  atGate,
  arriving,
  parked,
  paid,
  exiting,
  completed,
  unknown;

  static DriverVisitStage fromPhase(Object? phase, {required bool paid}) =>
      switch (phase) {
        'confirmed' => reserved,
        'at_gate' => atGate,
        'arriving' => arriving,
        'parked' => paid ? DriverVisitStage.paid : parked,
        'exiting' => exiting,
        'completed' => completed,
        _ => unknown,
      };
}

class DriverVisit {
  const DriverVisit({
    required this.stage,
    required this.facilityName,
    required this.slotCode,
    required this.referenceCode,
    this.bookingId,
    this.plate,
    this.startedAt,
    this.endedAt,
    this.feeMinor,
    this.receiptId,
  });

  factory DriverVisit.fromRow(Map<String, dynamic> row) {
    final booking = row['bookings'] as Map?;
    final facility = row['facilities'] as Map?;
    final slot = row['parking_slots'] as Map?;
    final vehicle = booking?['vehicles'] as Map?;
    final payments = row['payments'] as List? ?? const [];
    final paid = payments.any((item) => item['status'] == 'paid');
    final receiptId = payments
        .map((item) => (item['receipts'] as Map?)?['id'] as String?)
        .whereType<String>()
        .firstOrNull;
    return DriverVisit(
      stage: DriverVisitStage.fromPhase(row['phase'], paid: paid),
      facilityName: facility?['name'] as String? ?? 'Parking facility',
      slotCode: slot?['code'] as String? ?? '—',
      referenceCode: booking?['reference_code'] as String? ?? '—',
      bookingId: row['booking_id'] as String?,
      plate: vehicle?['registration_number'] as String?,
      startedAt: DateTime.tryParse('${row['started_at']}')?.toLocal(),
      endedAt: DateTime.tryParse('${row['ended_at']}')?.toLocal(),
      feeMinor: (row['final_amount_minor'] as num?)?.toInt(),
      receiptId: receiptId,
    );
  }

  final DriverVisitStage stage;
  final String facilityName;
  final String slotCode;
  final String referenceCode;
  final String? bookingId;
  final String? plate;
  final DateTime? startedAt;
  final DateTime? endedAt;
  final int? feeMinor;
  final String? receiptId;
}

/// Reads the requested visit even after it leaves the latest-active RPC.
/// The receipt relation also preserves older receipts after a simulated refund.
final driverVisitProvider = FutureProvider.autoDispose
    .family<DriverVisit?, String>((ref, sessionId) {
      ref.watch(authSessionControllerProvider);
      ref.watch(liveRevisionProvider);
      return SupabaseGateway.guard(() async {
        final client = SupabaseGateway.requireClient();
        final userId = client.auth.currentUser?.id;
        if (userId == null) {
          throw ApiException(message: 'Sign in to see this visit.');
        }
        final row = await client
            .from('parking_sessions')
            .select(
              'booking_id, phase, started_at, ended_at, final_amount_minor, '
              'facilities(name), parking_slots(code), '
              'bookings(reference_code, vehicles(registration_number)), '
              'payments(status, receipts(id))',
            )
            .eq('user_id', userId)
            .eq('id', sessionId)
            .maybeSingle();
        return row == null ? null : DriverVisit.fromRow(row);
      });
    });

/// Requests authorization; only the yard can complete the departure.
final requestDriverExitProvider = Provider<Future<void> Function(String)>(
  (ref) => (sessionId) async {
    await ref.read(parkingLifecycleApiProvider).departAfterPayment(sessionId);
    ref.invalidate(driverVisitProvider(sessionId));
    ref.invalidate(activeParkingSessionProvider);
    ref.invalidate(parkingHistoryItemsProvider);
    ref.invalidate(myBookingsProvider);
    ref.invalidate(facilitySlotsProvider);
  },
);
