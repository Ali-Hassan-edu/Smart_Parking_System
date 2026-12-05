import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/operator_dashboard/data/operator_feed_api.dart';

final operatorFeedApiProvider = Provider((ref) => const OperatorFeedApi());

final operatorBookingsProvider = FutureProvider.autoDispose
    .family<List<Map<String, dynamic>>, bool>((ref, confirmedOnly) {
      final auth = ref.watch(authSessionControllerProvider);
      ref.watch(liveRevisionProvider);
      if (!auth.signedIn || auth.session?.role == UserRole.driver) return [];
      return ref
          .watch(operatorFeedApiProvider)
          .bookings(confirmedOnly: confirmedOnly);
    });

final operatorEventsProvider = FutureProvider.autoDispose((ref) async {
  final auth = ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  if (!auth.signedIn || auth.session?.role == UserRole.driver) {
    return (gates: <Map<String, dynamic>>[], sensors: <Map<String, dynamic>>[]);
  }
  return ref.watch(operatorFeedApiProvider).events();
});

final staffFacilitiesProvider =
    FutureProvider.autoDispose<List<ParkingFacility>>((ref) async {
      final auth = ref.watch(authSessionControllerProvider);
      final session = auth.session;
      if (!auth.signedIn ||
          session == null ||
          session.role == UserRole.driver) {
        return [];
      }
      final facilities = await ref.watch(facilitiesProvider.future);
      final active = facilities.where((item) => item.isActive);
      if (session.role == UserRole.administrator) return active.toList();
      final rows = await staffRows(
        'user_facility_access',
        columns: 'facility_id',
        equals: {'user_id': session.userId},
        limit: 1000,
      );
      final ids = rows.map((row) => row['facility_id']).toSet();
      return active.where((item) => ids.contains(item.id)).toList();
    });

final staffSelectedFacilityIdProvider = StateProvider<String?>((ref) {
  ref.watch(
    authSessionControllerProvider.select((state) => state.session?.userId),
  );
  return null;
});

final staffYardFacilityProvider = Provider.autoDispose<ParkingFacility?>((ref) {
  final facilities =
      ref.watch(staffFacilitiesProvider).valueOrNull ??
      const <ParkingFacility>[];
  final selectedId = ref.watch(staffSelectedFacilityIdProvider);
  return facilities.where((item) => item.id == selectedId).firstOrNull ??
      facilities.firstOrNull;
});
