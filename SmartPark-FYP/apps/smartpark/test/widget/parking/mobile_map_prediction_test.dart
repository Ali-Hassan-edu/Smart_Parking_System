import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/parking/presentation/screens/live_parking_map_screen.dart';
import 'package:smartpark/features/parking/presentation/widgets/parking_bay_board.dart';
import 'package:smartpark/features/prediction/presentation/screens/parking_prediction_screen.dart';

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('phone fits the entire bay geometry and offers a readable list', (
    tester,
  ) async {
    phone(tester);
    final time = DateTime.utc(2026, 12, 4);
    final bays = [
      for (var row = 0; row < 4; row++)
        for (var col = 0; col < 10; col++)
          ParkingSlot(
            id: '$row-$col',
            facilityId: 'central',
            floorId: 'ground',
            zoneId: 'zone-$row',
            code:
                '${row == 3 ? 'B' : 'A'}-${((row % 3) * 10 + col + 1).toString().padLeft(2, '0')}',
            type: row == 3 ? SlotType.motorcycle : SlotType.car,
            reservationStatus: SlotStatus.available,
            occupancy: OccupancyStatus.empty,
            sensorHealth: SensorHealthStatus.healthy,
            x: (48 + col * 90).toDouble(),
            y: [20.0, 128.0, 240.0, 348.0][row],
            width: 72,
            height: row == 3 ? 48 : 52,
            createdAt: time,
            updatedAt: time,
          ),
    ];
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          facilitySlotsProvider('central').overrideWith((_) async => bays),
          facilitiesProvider.overrideWith((_) async => []),
        ],
        child: const MaterialApp(
          home: LiveParkingMapScreen(facilityId: 'central'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final board = tester.getRect(find.byType(ParkingBayBoard));
    final first = tester.getRect(find.byKey(const ValueKey('map-bay-0-0')));
    final second = tester.getRect(find.byKey(const ValueKey('map-bay-0-1')));
    final last = tester.getRect(find.byKey(const ValueKey('map-bay-3-9')));
    expect(first.right, lessThan(second.left));
    expect(last.right, lessThan(board.right));
    expect(last.bottom, lessThan(board.bottom));
    await tester.tap(find.byTooltip('Zoom in'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Fit map'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(const ValueKey('map-bay-0-0'))), first);
    await tester.tap(find.text('Bay list'));
    await tester.pumpAndSettle();
    expect(find.text('Bay A-01'), findsOneWidget);
    expect(find.text('Car · Available'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'prediction fits long facility names and shows the right midnight recommendation',
    (tester) async {
      phone(tester);
      const name =
          'SmartPark Central with a very long facility name for narrow screens';
      tester.view.physicalSize = const Size(320, 1100);
      await tester.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: const TextScaler.linear(1.35)),
            child: child!,
          ),
          home: Scaffold(
            body: ForecastBody(
              loadSnapshots: () async => [
                for (final (observed, occupied, free) in [
                  ('2026-12-04T18:00:00Z', 0, 6),
                  ('2026-12-04T19:00:00Z', 4, 2),
                ])
                  {
                    'facility_id': '5e5bed9c-beac-4f3d-bbf2-e95f5be5d55c',
                    'facilities': {'name': name},
                    'observed_at': observed,
                    'occupied_count': occupied,
                    'available_count': free,
                    'source': 'demonstration',
                  },
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('All facilities'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(name).last);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text('Typically quietest'), 160);
      await tester.pumpAndSettle();
      expect(find.text('Typically quietest'), findsOneWidget);
      expect(find.text('6.0 bays available on average'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Tue'), -170);
      await tester.drag(find.byType(ListView), const Offset(0, 100));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tue'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.textContaining('Not enough history'), 120);
      expect(find.textContaining('Not enough history'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
