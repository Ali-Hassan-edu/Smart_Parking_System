import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_live_parking_screen.dart';
import 'package:smartpark/features/alerts/presentation/screens/admin_alert_details_screen.dart';
import 'package:smartpark/features/alerts/presentation/screens/admin_alerts_screen.dart';
import 'package:smartpark/features/analytics/presentation/screens/admin_analytics_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_create_pricing_rule_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_pricing_rules_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_reservation_details_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_booking_calendar_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_reservations_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/admin_refund_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_details_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_health_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_add_facility_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_facilities_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_facility_details_screen.dart';
import 'package:smartpark/features/floors/presentation/screens/admin_floors_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_gate_control_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_gate_logs_screen.dart';
import 'package:smartpark/features/layout_editor/presentation/screens/admin_layout_editor_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_add_slot_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_parking_slots_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_slot_details_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/admin_transactions_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/admin_prediction_dashboard_screen.dart';
import 'package:smartpark/features/reports/presentation/screens/admin_reports_screen.dart';
import 'package:smartpark/features/roles/presentation/screens/admin_roles_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_parking_sessions_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_session_details_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_audit_logs_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_settings_screen.dart';
import 'package:smartpark/features/users/presentation/screens/admin_users_screen.dart';
import 'package:smartpark/features/zones/presentation/screens/admin_zones_screen.dart';

final adminRoutes = <RouteBase>[
  GoRoute(
    path: RoutePaths.adminAddFacility,
    name: RouteNames.adminAddFacility,
    builder: (context, state) => const AdminAddFacilityScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminLayoutEditor,
    name: RouteNames.adminLayoutEditor,
    builder: (context, state) => const AdminLayoutEditorScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminReservations,
    name: RouteNames.adminReservations,
    builder: (context, state) => const AdminReservationsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminBookingCalendar,
    name: RouteNames.adminBookingCalendar,
    builder: (context, state) => const AdminBookingCalendarScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminRefunds,
    name: RouteNames.adminRefunds,
    builder: (context, state) => const AdminRefundScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminTransactions,
    name: RouteNames.adminTransactions,
    builder: (context, state) => const AdminTransactionsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminLiveParking,
    name: RouteNames.adminLiveParking,
    builder: (context, state) => const AdminLiveParkingScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminCreatePricingRule,
    name: RouteNames.adminCreatePricingRule,
    builder: (context, state) => const AdminCreatePricingRuleScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminFacilities,
    name: RouteNames.adminFacilities,
    builder: (context, state) => const AdminFacilitiesScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminGateLogs,
    name: RouteNames.adminGateLogs,
    builder: (context, state) => const AdminGateLogsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminPredictionDashboard,
    name: RouteNames.adminPredictionDashboard,
    builder: (context, state) => const AdminPredictionDashboardScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminAuditLogs,
    name: RouteNames.adminAuditLogs,
    builder: (context, state) => const AdminAuditLogsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminAddSlot,
    name: RouteNames.adminAddSlot,
    builder: (context, state) => const AdminAddSlotScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminDashboard,
    name: RouteNames.adminDashboard,
    builder: (context, state) => const AdminDashboardScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminAnalytics,
    name: RouteNames.adminAnalytics,
    builder: (context, state) => const AdminAnalyticsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminParkingSessions,
    name: RouteNames.adminParkingSessions,
    builder: (context, state) => const AdminParkingSessionsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminSettings,
    name: RouteNames.adminSettings,
    builder: (context, state) => const AdminSettingsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminPricingRules,
    name: RouteNames.adminPricingRules,
    builder: (context, state) => const AdminPricingRulesScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminReports,
    name: RouteNames.adminReports,
    builder: (context, state) => const AdminReportsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminSensorHealth,
    name: RouteNames.adminSensorHealth,
    builder: (context, state) => const AdminSensorHealthScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminFloors,
    name: RouteNames.adminFloors,
    builder: (context, state) => const AdminFloorsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminAlerts,
    name: RouteNames.adminAlerts,
    builder: (context, state) => const AdminAlertsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminZones,
    name: RouteNames.adminZones,
    builder: (context, state) => const AdminZonesScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminParkingSlots,
    name: RouteNames.adminParkingSlots,
    builder: (context, state) => const AdminParkingSlotsScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminGateControl,
    name: RouteNames.adminGateControl,
    builder: (context, state) => const AdminGateControlScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminUsers,
    name: RouteNames.adminUsers,
    builder: (context, state) => const AdminUsersScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminRoles,
    name: RouteNames.adminRoles,
    builder: (context, state) => const AdminRolesScreen(),
  ),
  GoRoute(
    path: RoutePaths.adminReservationDetails,
    name: RouteNames.adminReservationDetails,
    builder: (context, state) => AdminReservationDetailsScreen(
      bookingId: state.pathParameters['bookingId'],
    ),
  ),
  GoRoute(
    path: RoutePaths.adminFacilityDetails,
    name: RouteNames.adminFacilityDetails,
    builder: (context, state) => AdminFacilityDetailsScreen(
      facilityId: state.pathParameters['facilityId'],
    ),
  ),
  GoRoute(
    path: RoutePaths.adminSessionDetails,
    name: RouteNames.adminSessionDetails,
    builder: (context, state) =>
        AdminSessionDetailsScreen(sessionId: state.pathParameters['sessionId']),
  ),
  GoRoute(
    path: RoutePaths.adminSensorDetails,
    name: RouteNames.adminSensorDetails,
    builder: (context, state) =>
        AdminSensorDetailsScreen(sensorId: state.pathParameters['sensorId']),
  ),
  GoRoute(
    path: RoutePaths.adminAlertDetails,
    name: RouteNames.adminAlertDetails,
    builder: (context, state) =>
        AdminAlertDetailsScreen(alertId: state.pathParameters['alertId']),
  ),
  GoRoute(
    path: RoutePaths.adminSlotDetails,
    name: RouteNames.adminSlotDetails,
    builder: (context, state) =>
        AdminSlotDetailsScreen(slotId: state.pathParameters['slotId']),
  ),
];
