import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/admin_route.dart';
import 'package:smartpark/core/routing/admin_routes.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/routing/simulation_routes.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/shared/layouts/admin_shell.dart';
import 'package:smartpark/shared/widgets/navigation/admin_sidebar.dart';

void main() {
  test('every protected admin route maps to the correct rail destination', () {
    final routes = [...adminRoutes, ...simulationRoutes].cast<GoRoute>();
    for (final route in routes) {
      final path = route.path.replaceAll(RegExp(r':\w+'), 'record-id');
      expect(adminDestinationFor(path), isNotNull, reason: route.path);
      expect(route.pageBuilder, isNotNull, reason: route.path);
    }
    expect(
      adminDestinationFor(RoutePaths.adminBookingCalendar)?.label,
      'Calendar',
    );
    expect(adminDestinationFor(RoutePaths.adminGateLogs)?.label, 'Gate log');
    expect(
      adminDestinationFor(RoutePaths.simulationOfflineQueue)?.label,
      'Offline queue',
    );
    expect(adminDestinationFor('/admin/reservations-old'), isNull);
  });

  test(
    'admin theme distinguishes focused, idle and motion-reduced controls',
    () {
      for (final brightness in Brightness.values) {
        final base = ThemeData(brightness: brightness);
        final theme = AdminConsoleTheme.apply(base, reduceMotion: false);
        final style = theme.filledButtonTheme.style!;
        expect(style.animationDuration, AdminConsoleTheme.fast);
        expect(
          style.backgroundColor!.resolve({WidgetState.focused}),
          isNot(style.backgroundColor!.resolve({})),
        );
        final reduced = AdminConsoleTheme.apply(base, reduceMotion: true);
        expect(
          reduced.filledButtonTheme.style!.animationDuration,
          Duration.zero,
        );
        expect(reduced.brightness, brightness);
      }
    },
  );

  for (final width in [360.0, 1440.0]) {
    testWidgets('admin navigation remains usable at ${width.round()}px', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = Size(width, 800);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);
      final router = GoRouter(
        initialLocation: RoutePaths.adminDashboard,
        routes: [
          ShellRoute(
            builder: (context, state, child) =>
                AdminShell(location: state.uri.path, child: child),
            routes: [
              adminRoute(
                path: RoutePaths.adminDashboard,
                name: 'test-dashboard',
                builder: (_, _) =>
                    const Scaffold(body: Text('Overview fixture')),
              ),
              adminRoute(
                path: RoutePaths.adminLiveParking,
                name: 'test-yard',
                builder: (_, _) => const Scaffold(body: Text('Yard fixture')),
              ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        ProviderScope(child: MaterialApp.router(routerConfig: router)),
      );
      await tester.pumpAndSettle();

      if (width < 1024) {
        await tester.tap(find.byTooltip('Open admin navigation'));
        await tester.pumpAndSettle();
      } else {
        await tester.tap(find.byTooltip('Collapse navigation'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Expand navigation'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Live map'));
      await tester.pumpAndSettle();
      expect(find.text('Yard fixture'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  for (final reduced in [true, false]) {
    testWidgets('admin routes ${reduced ? 'skip' : 'use'} page motion', (
      tester,
    ) async {
      final router = GoRouter(
        routes: [
          adminRoute(
            path: '/',
            name: 'test',
            builder: (_, _) => const _RouteProbe(),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(reduced ? '0ms' : '240ms'), findsOneWidget);
    });
  }
}

class _RouteProbe extends StatelessWidget {
  const _RouteProbe();

  @override
  Widget build(BuildContext context) =>
      Text('${ModalRoute.of(context)!.transitionDuration.inMilliseconds}ms');
}
