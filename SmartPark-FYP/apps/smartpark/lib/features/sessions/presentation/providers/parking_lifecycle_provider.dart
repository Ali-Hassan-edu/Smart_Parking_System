import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';

final parkingLifecycleApiProvider = Provider<ParkingLifecycleApi>((ref) {
  return const ParkingLifecycleApi();
});

final activeParkingSessionProvider = FutureProvider<Map<String, dynamic>?>((
  ref,
) async {
  ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  return ref.watch(parkingLifecycleApiProvider).activeSession();
});

final visitIdForBookingProvider = FutureProvider.autoDispose
    .family<String?, String>((ref, id) {
      ref.watch(authSessionControllerProvider);
      ref.watch(liveRevisionProvider);
      return ref.watch(parkingLifecycleApiProvider).visitIdForBooking(id);
    });

/// The latest entry-gate request for a booking: waiting, approved, rejected or withdrawn.
final latestEntryRequestProvider =
    FutureProvider.family<Map<String, dynamic>?, String>((
      ref,
      bookingId,
    ) async {
      ref.watch(authSessionControllerProvider);
      ref.watch(liveRevisionProvider);
      final client = SupabaseGateway.requireClientOrNull();
      if (client == null || bookingId.isEmpty) {
        return null;
      }
      final rows = await SupabaseGateway.guard(() {
        return client
            .from('entry_requests')
            .select('id, status, reason, requested_at, decided_at')
            .eq('booking_id', bookingId)
            .order('requested_at', ascending: false)
            .limit(1);
      });
      final list = rows as List;
      return list.isEmpty ? null : Map<String, dynamic>.from(list.first as Map);
    });

final parkingHistoryItemsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  return ref.watch(parkingLifecycleApiProvider).history();
});
