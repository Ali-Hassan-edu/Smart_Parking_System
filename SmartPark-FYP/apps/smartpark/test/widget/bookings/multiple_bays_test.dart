import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/bookings/presentation/screens/create_booking_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/review_booking_screen.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';

void main() {
  testWidgets(
    'phone reserves two bays for two distinct vehicles and opens both passes',
    (tester) async {
      tester.view.physicalSize = const Size(360, 720);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final time = DateTime.now();
      final api = _BookingApi();
      final router = GoRouter(
        initialLocation:
            '${RoutePaths.createBooking}?facilityId=central&slotId=first&arrival=now',
        routes: [
          GoRoute(
            path: RoutePaths.createBooking,
            builder: (_, _) => const CreateBookingScreen(),
          ),
          GoRoute(
            path: RoutePaths.reviewBooking,
            builder: (_, state) => ReviewBookingScreen(
              bookingIds: state.uri.queryParametersAll['bookingId'] ?? [],
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            quoteBookingProvider.overrideWithValue(api),
            facilitiesProvider.overrideWith(
              (_) async => [
                ParkingFacility(
                  id: 'central',
                  name: 'SmartPark Central',
                  address: '',
                  totalSlots: 2,
                  isActive: true,
                  createdAt: time,
                  updatedAt: time,
                ),
              ],
            ),
            facilitySlotsProvider('central').overrideWith(
              (_) async => [
                for (final (id, code) in [
                  ('first', 'A-01'),
                  ('second', 'A-02'),
                ])
                  ParkingSlot(
                    id: id,
                    facilityId: 'central',
                    floorId: 'ground',
                    zoneId: 'A',
                    code: code,
                    type: SlotType.car,
                    reservationStatus: SlotStatus.available,
                    occupancy: OccupancyStatus.empty,
                    sensorHealth: SensorHealthStatus.healthy,
                    createdAt: time,
                    updatedAt: time,
                  ),
              ],
            ),
            myVehiclesProvider.overrideWith(
              (_) async => [
                for (final (id, plate) in [
                  ('vehicle-1', 'TEST-001'),
                  ('vehicle-2', 'TEST-002'),
                ])
                  Vehicle(
                    id: id,
                    userId: 'driver',
                    plateNumber: plate,
                    type: VehicleType.car,
                    createdAt: time,
                    updatedAt: time,
                  ),
              ],
            ),
            myBookingsProvider.overrideWith(
              (_) async => [
                for (final (id, vehicle, slot) in [
                  ('booking-1', 'vehicle-1', 'first'),
                  ('booking-2', 'vehicle-2', 'second'),
                ])
                  Booking(
                    id: id,
                    userId: 'driver',
                    vehicleId: vehicle,
                    facilityId: 'central',
                    slotId: slot,
                    status: BookingStatus.confirmed,
                    scheduledStart: time,
                    scheduledEnd: time.add(const Duration(hours: 1)),
                    createdAt: time,
                    updatedAt: time,
                  ),
              ],
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.byTooltip('Add a bay'), 200);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Add a bay'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Bay 1 · vehicle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bay 1 · vehicle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TEST-001 · car').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Bay 2 · vehicle'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bay 2 · vehicle'));
      await tester.pumpAndSettle();
      expect(find.text('TEST-001 · car'), findsOneWidget);
      await tester.tap(find.text('TEST-002 · car').last);
      await tester.pumpAndSettle();

      final submit = find.text('Reserve 2 bays');
      await tester.scrollUntilVisible(submit, 220);
      await tester.tap(submit);
      await tester.pumpAndSettle();
      expect(api.vehicleIds, ['vehicle-1', 'vehicle-2']);
      expect(api.preferred, 'first');
      expect(find.text('Your reserved bays'), findsOneWidget);
      expect(find.text('Bay A-01 · TEST-001'), findsOneWidget);
      expect(find.text('Bay A-02 · TEST-002'), findsOneWidget);
      expect(find.text('Open gate pass'), findsNWidgets(2));
      expect(tester.takeException(), isNull);
    },
  );
}

class _BookingApi extends BookingRemoteDataSource {
  List<String>? vehicleIds;
  String? preferred;

  @override
  Future<List<String>> reserveBays({
    required String facilityId,
    required List<String> vehicleIds,
    required DateTime start,
    required DateTime end,
    String? preferredSlotId,
  }) async {
    this.vehicleIds = vehicleIds;
    preferred = preferredSlotId;
    return ['booking-1', 'booking-2'];
  }
}
