import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/admin_route.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/simulation/presentation/screens/yard_workspace.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_event_logs_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_offline_queue_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_scenarios_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_settings_screen.dart';

final simulationRoutes = <RouteBase>[
  adminRoute(
    path: RoutePaths.simulationOfflineQueue,
    name: RouteNames.simulationOfflineQueue,
    builder: (context, state) => const SimulationOfflineQueueScreen(),
  ),
  adminRoute(
    path: RoutePaths.simulationScenarios,
    name: RouteNames.simulationScenarios,
    builder: (context, state) => const SimulationScenariosScreen(),
  ),
  adminRoute(
    path: RoutePaths.simulationSettings,
    name: RouteNames.simulationSettings,
    builder: (context, state) => const SimulationSettingsScreen(),
  ),
  adminRoute(
    path: RoutePaths.simulationEventLogs,
    name: RouteNames.simulationEventLogs,
    builder: (context, state) => const SimulationEventLogsScreen(),
  ),
  adminRoute(
    path: RoutePaths.simulationDashboard,
    name: RouteNames.simulationDashboard,
    builder: (context, state) =>
        const YardWorkspace(adminView: true, twin: true),
  ),
];
