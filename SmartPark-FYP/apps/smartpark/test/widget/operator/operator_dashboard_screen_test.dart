import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/authentication/presentation/states/auth_session_state.dart';
import 'package:smartpark/features/facilities/domain/entities/parking_facility.dart';
import 'package:smartpark/features/operator_dashboard/data/operator_feed_api.dart';
import 'package:smartpark/features/operator_dashboard/presentation/providers/operator_feed_provider.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_booking_feed.dart';

void main() {
  testWidgets('operator dashboard shows its title', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: OperatorDashboardScreen())),
    );
    expect(find.text('Operator console'), findsOneWidget);
  });

  testWidgets(
    'reservation feed reloads on realtime revision and updates a stable booking row',
    (tester) async {
      final api = _FeedApi();
      final container = ProviderContainer(
        overrides: [
          authSessionControllerProvider.overrideWith(_OperatorAuth.new),
          operatorFeedApiProvider.overrideWithValue(api),
          staffFacilitiesProvider.overrideWith(
            (ref) async => <ParkingFacility>[],
          ),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(home: Scaffold(body: OperatorBookingFeed())),
        ),
      );
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      api.pending.complete([]);
      await tester.pumpAndSettle();
      expect(
        find.text('New driver reservations will appear here.'),
        findsOneWidget,
      );
      api.pending = Completer();
      container.read(liveRevisionProvider.notifier).bump();
      await tester.pump();
      api.pending.complete([_booking('confirmed')]);
      await tester.pumpAndSettle();
      expect(find.text('SP-TEST · Bay A-01'), findsOneWidget);
      expect(find.text('Test Driver · TEST-01 · Test Yard'), findsOneWidget);
      expect(find.text('Confirmed'), findsOneWidget);
      api.pending = Completer();
      container.read(liveRevisionProvider.notifier).bump();
      await tester.pump();
      api.pending.complete([_booking('completed')]);
      await tester.pumpAndSettle();
      expect(find.text('SP-TEST · Bay A-01'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Confirmed'), findsNothing);
      expect(api.requests, 3);
    },
  );
}

class _OperatorAuth extends AuthSessionController {
  @override
  AuthSessionState build() => AuthSessionState(
    session: AuthSession(
      userId: 'operator',
      role: UserRole.operator,
      expiresAt: DateTime(2100),
      token: 'test',
      email: 'operator@example.test',
      fullName: 'Test Operator',
    ),
  );
}

class _FeedApi extends OperatorFeedApi {
  var pending = Completer<List<Map<String, dynamic>>>();
  int requests = 0;

  @override
  Future<List<Map<String, dynamic>>> bookings({bool confirmedOnly = false}) {
    requests++;
    return pending.future;
  }
}

Map<String, dynamic> _booking(String status) => {
  'id': 'booking',
  'reference_code': 'SP-TEST',
  'slot_code': 'A-01',
  'driver_name': 'Test Driver',
  'plate': 'TEST-01',
  'facility_name': 'Test Yard',
  'status': status,
  'created_at': '2026-12-04T10:00:00Z',
  'scheduled_arrival_at': '2026-12-04T11:00:00Z',
};
