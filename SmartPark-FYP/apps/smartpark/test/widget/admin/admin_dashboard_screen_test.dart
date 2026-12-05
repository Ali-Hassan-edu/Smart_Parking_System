import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/simulation/presentation/widgets/live_fleet_map.dart';

void main() {
  testWidgets('bay allocation does not count occupied reservations twice', (
    tester,
  ) async {
    final date = DateTime.utc(2026, 12, 4);
    final facility = ParkingFacility(
      id: 'yard',
      name: 'Test yard',
      address: '',
      totalSlots: 4,
      isActive: true,
      createdAt: date,
      updatedAt: date,
    );
    ParkingSlot slot(String id, SlotStatus status, OccupancyStatus occupancy) =>
        ParkingSlot(
          id: id,
          facilityId: facility.id,
          floorId: 'floor',
          zoneId: 'zone',
          code: id,
          type: SlotType.car,
          reservationStatus: status,
          occupancy: occupancy,
          sensorHealth: SensorHealthStatus.healthy,
          createdAt: date,
          updatedAt: date,
        );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          facilitiesProvider.overrideWith((ref) async => [facility]),
          facilitySlotsProvider.overrideWith(
            (ref, id) async => [
              slot('A', SlotStatus.available, OccupancyStatus.empty),
              slot('B', SlotStatus.reserved, OccupancyStatus.occupied),
              slot('C', SlotStatus.reserved, OccupancyStatus.empty),
              slot('D', SlotStatus.outOfService, OccupancyStatus.empty),
            ],
          ),
          liveSessionsProvider.overrideWith((ref) async => []),
        ],
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: child!,
          ),
          home: const AdminDashboardScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    for (final (label, total) in [
      ('Total bays', '4'),
      ('Available', '1'),
      ('Reserved', '1'),
      ('Occupied', '1'),
      ('Unavailable', '1'),
    ]) {
      final card = find.ancestor(
        of: find.text(label),
        matching: find.byType(Card),
      );
      expect(
        find.descendant(of: card, matching: find.text(total)),
        findsOneWidget,
      );
    }
  });

  for (final width in [360.0, 1440.0]) {
    testWidgets('admin dashboard fits a ${width.round()}px viewport', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 900);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [facilitiesProvider.overrideWith((ref) async => [])],
          child: const MaterialApp(home: AdminDashboardScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Parking operations'), findsOneWidget);
      expect(find.text('Bay availability'), findsOneWidget);
      expect(find.text('No active facility is available.'), findsOneWidget);
      expect(find.text('Open live yard'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
