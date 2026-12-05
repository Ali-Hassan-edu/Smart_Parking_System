import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/admin_routes.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/routing/simulation_routes.dart';
import 'package:smartpark/shared/layouts/admin_shell.dart';

void main() {
  for (final (width, brightness) in [
    (360.0, Brightness.light),
    (1440.0, Brightness.dark),
  ]) {
    testWidgets(
      'routed admin pages render at ${width.round()}px in ${brightness.name} mode',
      (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width, 800);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetPhysicalSize);
        final routes = [...adminRoutes, ...simulationRoutes].cast<GoRoute>();
        // Exercise registered pages without a server or a real staff account.
        // The production router's authorization remains unchanged.
        final router = GoRouter(
          initialLocation: RoutePaths.adminDashboard,
          routes: [
            ShellRoute(
              builder: (context, state, child) =>
                  AdminShell(location: state.uri.path, child: child),
              routes: routes,
            ),
          ],
        );
        addTearDown(router.dispose);
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp.router(
              routerConfig: router,
              theme: ThemeData(brightness: brightness),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
            ),
          ),
        );
        for (final route in routes) {
          final location = route.path.replaceAll(RegExp(r':\w+'), 'record-id');
          router.go(location);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));
          expect(router.routeInformationProvider.value.uri.path, location);
          expect(find.byType(AdminShell), findsOneWidget, reason: route.path);
          expect(tester.takeException(), isNull, reason: route.path);
        }
      },
    );
  }
}
