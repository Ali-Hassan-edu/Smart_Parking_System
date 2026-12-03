import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/device_health/presentation/screens/operator_sensor_alerts_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_exit_validation_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_gate_control_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_verify_ticket_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_walk_in_registration_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_activity_logs_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_live_parking_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_pending_arrivals_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_simulator_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/operator_profile_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/operator_active_sessions_screen.dart';

final operatorRoutes = <RouteBase>[
  GoRoute(
    path: RoutePaths.operatorExitValidation,
    name: RouteNames.operatorExitValidation,
    builder: (context, state) => const OperatorExitValidationScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorVerifyTicket,
    name: RouteNames.operatorVerifyTicket,
    builder: (context, state) => const OperatorVerifyTicketScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorLiveParking,
    name: RouteNames.operatorLiveParking,
    builder: (context, state) => const OperatorLiveParkingScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorSimulator,
    name: RouteNames.operatorSimulator,
    builder: (context, state) => const OperatorSimulatorScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorDashboard,
    name: RouteNames.operatorDashboard,
    builder: (context, state) => const OperatorDashboardScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorActiveSessions,
    name: RouteNames.operatorActiveSessions,
    builder: (context, state) => const OperatorActiveSessionsScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorActivityLogs,
    name: RouteNames.operatorActivityLogs,
    builder: (context, state) => const OperatorActivityLogsScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorPendingArrivals,
    name: RouteNames.operatorPendingArrivals,
    builder: (context, state) => const OperatorPendingArrivalsScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorWalkInRegistration,
    name: RouteNames.operatorWalkInRegistration,
    builder: (context, state) => const OperatorWalkInRegistrationScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorProfile,
    name: RouteNames.operatorProfile,
    builder: (context, state) => const OperatorProfileScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorSensorAlerts,
    name: RouteNames.operatorSensorAlerts,
    builder: (context, state) => const OperatorSensorAlertsScreen(),
  ),
  GoRoute(
    path: RoutePaths.operatorGateControl,
    name: RouteNames.operatorGateControl,
    builder: (context, state) => const OperatorGateControlScreen(),
  ),
];
