import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/guidance/presentation/screens/parking_guidance_screen.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';

void main() {
  testWidgets('a driver can open the exact visit for their second booking', (
    tester,
  ) async {
    final time = DateTime.now();
    final router = GoRouter(
      initialLocation: RoutePaths.parkingGuidance.replaceFirst(
        ':bookingId',
        'second',
      ),
      routes: [
        GoRoute(
          path: RoutePaths.parkingGuidance,
          builder: (_, state) => ParkingGuidanceScreen(
            bookingId: state.pathParameters['bookingId'],
          ),
        ),
        GoRoute(
          path: RoutePaths.activeSession,
          builder: (_, state) =>
              Text('Visit ${state.pathParameters['sessionId']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          myBookingsProvider.overrideWith(
            (_) async => [
              for (final id in ['first', 'second'])
                Booking(
                  id: id,
                  userId: 'driver',
                  vehicleId: 'vehicle-$id',
                  facilityId: 'central',
                  slotId: 'slot-$id',
                  status: BookingStatus.checkedIn,
                  scheduledStart: time,
                  scheduledEnd: time.add(const Duration(hours: 1)),
                  createdAt: time,
                  updatedAt: time,
                ),
            ],
          ),
          activeParkingSessionProvider.overrideWith(
            (_) async => {'sessionId': 'wrong-session'},
          ),
          visitIdForBookingProvider(
            'second',
          ).overrideWith((_) async => 'second-session'),
          latestEntryRequestProvider('second').overrideWith((_) async => null),
          facilitiesProvider.overrideWith((_) async => []),
          facilitySlotsProvider('central').overrideWith((_) async => []),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open parking visit'));
    await tester.pumpAndSettle();
    expect(find.text('Visit second-session'), findsOneWidget);
    expect(find.text('Visit wrong-session'), findsNothing);
  });
}
