import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/billing/presentation/screens/checkout_screen.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/features/sessions/presentation/providers/driver_visit_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';

void main() {
  testWidgets(
    'phone pays from the demo wallet and requests exit for the same visit',
    (tester) async {
      tester.view.physicalSize = const Size(320, 660);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final api = _WalletApi();
      String? requestedExit;
      final router = GoRouter(
        initialLocation: RoutePaths.checkout.replaceFirst(
          ':sessionId',
          'visit-2',
        ),
        routes: [
          GoRoute(
            path: RoutePaths.checkout,
            builder: (_, state) =>
                CheckoutScreen(sessionId: state.pathParameters['sessionId']),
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
            parkingLifecycleApiProvider.overrideWithValue(api),
            driverVisitProvider('visit-2').overrideWith(
              (_) async => DriverVisit(
                stage: api.paid == null
                    ? DriverVisitStage.parked
                    : DriverVisitStage.paid,
                facilityName: 'SmartPark Central',
                slotCode: 'A-30',
                referenceCode: 'SP-TEST',
                feeMinor: 12000,
              ),
            ),
            requestDriverExitProvider.overrideWithValue(
              (id) async => requestedExit = id,
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();
      final pay = find.text('Pay PKR 120.00 from demo wallet');
      await tester.scrollUntilVisible(pay, 180);
      await tester.drag(find.byType(ListView), const Offset(0, -180));
      await tester.pumpAndSettle();
      await tester.tap(pay);
      await tester.pumpAndSettle();
      expect(api.paid, 'visit-2');
      expect(api.paymentKey, isNotEmpty);
      final leave = find.text('Leave parking');
      await tester.scrollUntilVisible(leave, 180);
      await tester.ensureVisible(leave);
      await tester.pumpAndSettle();
      await tester.tap(leave);
      await tester.pumpAndSettle();
      expect(requestedExit, 'visit-2');
      expect(find.text('Visit visit-2'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}

class _WalletApi extends ParkingLifecycleApi {
  String? paid;
  String? paymentKey;

  @override
  Future<Map<String, dynamic>> quoteCheckout(String sessionId) async => {
    'currency': 'PKR',
    'totalMinor': 12000,
    'walletBalanceMinor': 30000,
    'baseMinor': 12000,
    'surchargeMinor': 0,
    'facilityName': 'SmartPark Central',
    'slotCode': 'A-30',
    'plate': 'DEMO-123',
    'referenceCode': 'SP-TEST',
  };

  @override
  Future<Map<String, dynamic>> pay(
    String sessionId,
    String idempotencyKey,
  ) async {
    paid = sessionId;
    paymentKey = idempotencyKey;
    return {'status': 'paid', 'amountMinor': 12000, 'balanceMinor': 18000};
  }
}
