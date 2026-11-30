import 'package:smartpark/features/dev_tools/presentation/models/screen_preview_entry.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_live_parking_screen.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_system_overview_screen.dart';
import 'package:smartpark/features/alerts/presentation/screens/admin_alert_details_screen.dart';
import 'package:smartpark/features/alerts/presentation/screens/admin_alerts_screen.dart';
import 'package:smartpark/features/analytics/presentation/screens/admin_analytics_screen.dart';
import 'package:smartpark/features/analytics/presentation/screens/admin_occupancy_analytics_screen.dart';
import 'package:smartpark/features/analytics/presentation/screens/admin_peak_hours_screen.dart';
import 'package:smartpark/features/analytics/presentation/screens/admin_revenue_analytics_screen.dart';
import 'package:smartpark/features/analytics/presentation/screens/admin_slot_utilization_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/admin_login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/authentication_success_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/forgot_password_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/login_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/otp_verification_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/register_screen.dart';
import 'package:smartpark/features/authentication/presentation/screens/reset_password_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_create_pricing_rule_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_edit_pricing_rule_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_pricing_preview_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_pricing_rules_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/billing_summary_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/checkout_screen.dart';
import 'package:smartpark/features/billing/presentation/screens/fee_breakdown_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/active_bookings_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_booking_calendar_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_cancel_reservation_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_reservation_details_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_reservations_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/booking_confirmation_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/booking_conflict_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/booking_details_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/booking_expired_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/booking_success_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/cancel_booking_sheet.dart';
import 'package:smartpark/features/bookings/presentation/screens/create_booking_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/my_bookings_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/past_bookings_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/review_booking_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/upcoming_bookings_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_details_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_diagnostics_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_health_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_readings_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/admin_sensor_recalibration_screen.dart';
import 'package:smartpark/features/device_health/presentation/screens/operator_sensor_alerts_screen.dart';
import 'package:smartpark/features/driver_dashboard/presentation/screens/driver_home_screen.dart';
import 'package:smartpark/features/driver_dashboard/presentation/screens/guest_home_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_add_facility_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_edit_facility_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_facilities_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/admin_facility_details_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_discovery_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_facility_details_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_facility_list_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_filter_sheet.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_full_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_search_screen.dart';
import 'package:smartpark/features/floors/presentation/screens/admin_add_floor_screen.dart';
import 'package:smartpark/features/floors/presentation/screens/admin_edit_floor_screen.dart';
import 'package:smartpark/features/floors/presentation/screens/admin_floors_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_entry_gate_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_exit_gate_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_exit_validation_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_gate_control_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_gate_logs_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_verify_ticket_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/admin_walk_in_vehicle_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_exit_validation_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_gate_control_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_verify_ticket_screen.dart';
import 'package:smartpark/features/gate_control/presentation/screens/operator_walk_in_registration_screen.dart';
import 'package:smartpark/features/guidance/presentation/screens/arrival_instructions_screen.dart';
import 'package:smartpark/features/guidance/presentation/screens/parking_guidance_screen.dart';
import 'package:smartpark/features/history/presentation/screens/history_details_screen.dart';
import 'package:smartpark/features/history/presentation/screens/parking_history_screen.dart';
import 'package:smartpark/features/layout_editor/presentation/screens/admin_layout_editor_screen.dart';
import 'package:smartpark/features/layout_editor/presentation/screens/admin_layout_preview_screen.dart';
import 'package:smartpark/features/layout_editor/presentation/screens/admin_layout_settings_screen.dart';
import 'package:smartpark/features/notifications/presentation/screens/admin_notifications_screen.dart';
import 'package:smartpark/features/notifications/presentation/screens/notification_details_screen.dart';
import 'package:smartpark/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:smartpark/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:smartpark/features/onboarding/presentation/screens/onboarding_find_parking_screen.dart';
import 'package:smartpark/features/onboarding/presentation/screens/onboarding_payment_screen.dart';
import 'package:smartpark/features/onboarding/presentation/screens/onboarding_reservation_screen.dart';
import 'package:smartpark/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_activity_logs_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_live_parking_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_pending_arrivals_screen.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_simulator_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_add_slot_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_edit_slot_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_parking_slots_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_slot_details_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/admin_slot_status_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/live_parking_map_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/parking_map_offline_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/parking_slot_details_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/parking_slot_selection_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/parking_slot_unavailable_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/admin_payment_summary_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/admin_refund_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/admin_transaction_details_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/admin_transactions_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/insufficient_balance_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/payment_confirmation_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/payment_failed_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/payment_method_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/payment_success_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/admin_historical_data_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/admin_prediction_dashboard_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/admin_prediction_details_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/parking_prediction_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/prediction_details_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/admin_edit_profile_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/admin_profile_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/operator_profile_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/profile_screen.dart';
import 'package:smartpark/features/receipts/presentation/screens/parking_receipt_screen.dart';
import 'package:smartpark/features/receipts/presentation/screens/receipt_preview_screen.dart';
import 'package:smartpark/features/reports/presentation/screens/admin_export_history_screen.dart';
import 'package:smartpark/features/reports/presentation/screens/admin_report_preview_screen.dart';
import 'package:smartpark/features/reports/presentation/screens/admin_reports_screen.dart';
import 'package:smartpark/features/roles/presentation/screens/admin_permissions_screen.dart';
import 'package:smartpark/features/roles/presentation/screens/admin_roles_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/active_session_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_active_sessions_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_completed_sessions_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_overstay_sessions_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_parking_sessions_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/admin_session_details_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/exit_authorized_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/extend_parking_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/operator_active_sessions_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/overstay_warning_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/session_completed_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/session_details_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/about_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_audit_logs_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_notification_settings_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_security_settings_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_settings_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/admin_simulation_settings_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/change_password_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/settings_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/terms_conditions_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_dashboard_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_event_logs_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_full_capacity_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_fullscreen_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_gate_events_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_occupancy_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_offline_queue_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_offline_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_reconnection_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_scenarios_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_sensor_failure_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_sensor_readings_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_settings_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_vehicle_entry_screen.dart';
import 'package:smartpark/features/simulation/presentation/screens/simulation_vehicle_exit_screen.dart';
import 'package:smartpark/features/splash/presentation/screens/splash_screen.dart';
import 'package:smartpark/features/support/presentation/screens/faq_screen.dart';
import 'package:smartpark/features/support/presentation/screens/help_support_screen.dart';
import 'package:smartpark/features/support/presentation/screens/report_problem_screen.dart';
import 'package:smartpark/features/tickets/presentation/screens/qr_ticket_screen.dart';
import 'package:smartpark/features/tickets/presentation/screens/ticket_details_screen.dart';
import 'package:smartpark/features/tickets/presentation/screens/ticket_expired_screen.dart';
import 'package:smartpark/features/tickets/presentation/screens/ticket_validated_screen.dart';
import 'package:smartpark/features/users/presentation/screens/admin_add_user_screen.dart';
import 'package:smartpark/features/users/presentation/screens/admin_blocked_users_screen.dart';
import 'package:smartpark/features/users/presentation/screens/admin_edit_user_screen.dart';
import 'package:smartpark/features/users/presentation/screens/admin_user_details_screen.dart';
import 'package:smartpark/features/users/presentation/screens/admin_users_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/add_vehicle_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/edit_vehicle_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/my_vehicles_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/vehicle_details_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/vehicle_selection_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/add_demo_funds_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/wallet_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/wallet_topup_success_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/wallet_transaction_details_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/wallet_transactions_screen.dart';
import 'package:smartpark/features/zones/presentation/screens/admin_add_zone_screen.dart';
import 'package:smartpark/features/zones/presentation/screens/admin_edit_zone_screen.dart';
import 'package:smartpark/features/zones/presentation/screens/admin_zones_screen.dart';

final screenPreviewEntries = <ScreenPreviewEntry>[
  ScreenPreviewEntry(
    id: 'splash_screen',
    group: 'Authentication',
    title: 'SmartPark',
    location: '/splash',
    builder: (context) => const SplashScreen(),
  ),
  ScreenPreviewEntry(
    id: 'onboarding_screen',
    group: 'Authentication',
    title: 'Welcome',
    location: '/onboarding',
    builder: (context) => const OnboardingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'onboarding_find_parking_screen',
    group: 'Authentication',
    title: 'Find parking',
    location: '/dev/preview/onboarding_find_parking_screen',
    builder: (context) => const OnboardingFindParkingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'onboarding_reservation_screen',
    group: 'Authentication',
    title: 'Reserve a slot',
    location: '/dev/preview/onboarding_reservation_screen',
    builder: (context) => const OnboardingReservationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'onboarding_payment_screen',
    group: 'Authentication',
    title: 'Pay in the app',
    location: '/dev/preview/onboarding_payment_screen',
    builder: (context) => const OnboardingPaymentScreen(),
  ),
  ScreenPreviewEntry(
    id: 'login_screen',
    group: 'Authentication',
    title: 'Login',
    location: '/login',
    builder: (context) => const LoginScreen(),
  ),
  ScreenPreviewEntry(
    id: 'register_screen',
    group: 'Authentication',
    title: 'Create account',
    location: '/register',
    builder: (context) => const RegisterScreen(),
  ),
  ScreenPreviewEntry(
    id: 'forgot_password_screen',
    group: 'Authentication',
    title: 'Forgot password',
    location: '/forgot-password',
    builder: (context) => const ForgotPasswordScreen(),
  ),
  ScreenPreviewEntry(
    id: 'otp_verification_screen',
    group: 'Authentication',
    title: 'Verify code',
    location: '/verify-otp',
    builder: (context) => const OtpVerificationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'reset_password_screen',
    group: 'Authentication',
    title: 'Reset password',
    location: '/reset-password',
    builder: (context) => const ResetPasswordScreen(),
  ),
  ScreenPreviewEntry(
    id: 'authentication_success_screen',
    group: 'Dialogs and alternative states',
    title: 'Account ready',
    location: '/dev/preview/authentication_success_screen',
    builder: (context) => const AuthenticationSuccessScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_login_screen',
    group: 'Administrator',
    title: 'Administrator login',
    location: '/admin/login',
    builder: (context) => const AdminLoginScreen(),
  ),
  ScreenPreviewEntry(
    id: 'driver_home_screen',
    group: 'Driver',
    title: 'Home',
    location: '/driver/home',
    builder: (context) => const DriverHomeScreen(),
  ),
  ScreenPreviewEntry(
    id: 'guest_home_screen',
    group: 'Driver',
    title: 'Guest home',
    location: '/dev/preview/guest_home_screen',
    builder: (context) => const GuestHomeScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_discovery_screen',
    group: 'Parking',
    title: 'Find parking',
    location: '/driver/parking',
    builder: (context) => const ParkingDiscoveryScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_facility_list_screen',
    group: 'Parking',
    title: 'Facilities',
    location: '/driver/facilities',
    builder: (context) => const ParkingFacilityListScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_facility_details_screen',
    group: 'Parking',
    title: 'Facility details',
    location: '/driver/facilities/demo-facility',
    builder: (context) =>
        const ParkingFacilityDetailsScreen(facilityId: 'demo-facility'),
  ),
  ScreenPreviewEntry(
    id: 'parking_search_screen',
    group: 'Parking',
    title: 'Search parking',
    location: '/dev/preview/parking_search_screen',
    builder: (context) => const ParkingSearchScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_filter_sheet',
    group: 'Dialogs and alternative states',
    title: 'Filter parking',
    location: '/dev/preview/parking_filter_sheet',
    builder: (context) => const ParkingFilterSheet(),
  ),
  ScreenPreviewEntry(
    id: 'parking_full_screen',
    group: 'Dialogs and alternative states',
    title: 'Parking full',
    location: '/dev/preview/parking_full_screen',
    builder: (context) => const ParkingFullScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_facilities_screen',
    group: 'Administrator',
    title: 'Facilities',
    location: '/admin/facilities',
    builder: (context) => const AdminFacilitiesScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_add_facility_screen',
    group: 'Administrator',
    title: 'Add facility',
    location: '/admin/facilities/add',
    builder: (context) => const AdminAddFacilityScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_facility_screen',
    group: 'Administrator',
    title: 'Edit facility',
    location: '/dev/preview/admin_edit_facility_screen',
    builder: (context) => const AdminEditFacilityScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_facility_details_screen',
    group: 'Administrator',
    title: 'Facility details',
    location: '/admin/facilities/demo-facility',
    builder: (context) =>
        const AdminFacilityDetailsScreen(facilityId: 'demo-facility'),
  ),
  ScreenPreviewEntry(
    id: 'admin_floors_screen',
    group: 'Administrator',
    title: 'Floors',
    location: '/admin/floors',
    builder: (context) => const AdminFloorsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_add_floor_screen',
    group: 'Administrator',
    title: 'Add floor',
    location: '/dev/preview/admin_add_floor_screen',
    builder: (context) => const AdminAddFloorScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_floor_screen',
    group: 'Administrator',
    title: 'Edit floor',
    location: '/dev/preview/admin_edit_floor_screen',
    builder: (context) => const AdminEditFloorScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_zones_screen',
    group: 'Administrator',
    title: 'Zones',
    location: '/admin/zones',
    builder: (context) => const AdminZonesScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_add_zone_screen',
    group: 'Administrator',
    title: 'Add zone',
    location: '/dev/preview/admin_add_zone_screen',
    builder: (context) => const AdminAddZoneScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_zone_screen',
    group: 'Administrator',
    title: 'Edit zone',
    location: '/dev/preview/admin_edit_zone_screen',
    builder: (context) => const AdminEditZoneScreen(),
  ),
  ScreenPreviewEntry(
    id: 'live_parking_map_screen',
    group: 'Parking',
    title: 'Live map',
    location: '/driver/parking-map/demo-facility',
    builder: (context) =>
        const LiveParkingMapScreen(facilityId: 'demo-facility'),
  ),
  ScreenPreviewEntry(
    id: 'parking_slot_details_screen',
    group: 'Parking',
    title: 'Slot details',
    location: '/driver/slots/demo-slot',
    builder: (context) => const ParkingSlotDetailsScreen(slotId: 'demo-slot'),
  ),
  ScreenPreviewEntry(
    id: 'parking_slot_selection_screen',
    group: 'Parking',
    title: 'Select a slot',
    location: '/dev/preview/parking_slot_selection_screen',
    builder: (context) => const ParkingSlotSelectionScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_slot_unavailable_screen',
    group: 'Dialogs and alternative states',
    title: 'Slot unavailable',
    location: '/dev/preview/parking_slot_unavailable_screen',
    builder: (context) => const ParkingSlotUnavailableScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_map_offline_screen',
    group: 'Dialogs and alternative states',
    title: 'Map offline',
    location: '/dev/preview/parking_map_offline_screen',
    builder: (context) => const ParkingMapOfflineScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_parking_slots_screen',
    group: 'Administrator',
    title: 'Parking slots',
    location: '/admin/slots',
    builder: (context) => const AdminParkingSlotsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_add_slot_screen',
    group: 'Administrator',
    title: 'Add slot',
    location: '/admin/slots/add',
    builder: (context) => const AdminAddSlotScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_slot_screen',
    group: 'Administrator',
    title: 'Edit slot',
    location: '/dev/preview/admin_edit_slot_screen',
    builder: (context) => const AdminEditSlotScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_slot_details_screen',
    group: 'Administrator',
    title: 'Slot details',
    location: '/admin/slots/demo-slot',
    builder: (context) => const AdminSlotDetailsScreen(slotId: 'demo-slot'),
  ),
  ScreenPreviewEntry(
    id: 'admin_slot_status_screen',
    group: 'Administrator',
    title: 'Slot status',
    location: '/dev/preview/admin_slot_status_screen',
    builder: (context) => const AdminSlotStatusScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_layout_editor_screen',
    group: 'Administrator',
    title: 'Layout editor',
    location: '/admin/layout-editor',
    builder: (context) => const AdminLayoutEditorScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_layout_preview_screen',
    group: 'Administrator',
    title: 'Layout preview',
    location: '/dev/preview/admin_layout_preview_screen',
    builder: (context) => const AdminLayoutPreviewScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_layout_settings_screen',
    group: 'Administrator',
    title: 'Layout settings',
    location: '/dev/preview/admin_layout_settings_screen',
    builder: (context) => const AdminLayoutSettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'my_vehicles_screen',
    group: 'Driver',
    title: 'My vehicles',
    location: '/driver/vehicles',
    builder: (context) => const MyVehiclesScreen(),
  ),
  ScreenPreviewEntry(
    id: 'add_vehicle_screen',
    group: 'Driver',
    title: 'Add vehicle',
    location: '/driver/vehicles/add',
    builder: (context) => const AddVehicleScreen(),
  ),
  ScreenPreviewEntry(
    id: 'edit_vehicle_screen',
    group: 'Driver',
    title: 'Edit vehicle',
    location: '/driver/vehicles/demo-vehicle/edit',
    builder: (context) => const EditVehicleScreen(vehicleId: 'demo-vehicle'),
  ),
  ScreenPreviewEntry(
    id: 'vehicle_details_screen',
    group: 'Driver',
    title: 'Vehicle details',
    location: '/dev/preview/vehicle_details_screen',
    builder: (context) => const VehicleDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'vehicle_selection_screen',
    group: 'Driver',
    title: 'Select vehicle',
    location: '/dev/preview/vehicle_selection_screen',
    builder: (context) => const VehicleSelectionScreen(),
  ),
  ScreenPreviewEntry(
    id: 'my_bookings_screen',
    group: 'Bookings',
    title: 'My bookings',
    location: '/driver/bookings',
    builder: (context) => const MyBookingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'create_booking_screen',
    group: 'Bookings',
    title: 'Create booking',
    location: '/driver/bookings/create',
    builder: (context) => const CreateBookingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'review_booking_screen',
    group: 'Bookings',
    title: 'Review booking',
    location: '/driver/bookings/review',
    builder: (context) => const ReviewBookingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'booking_details_screen',
    group: 'Bookings',
    title: 'Booking details',
    location: '/driver/bookings/demo-booking',
    builder: (context) => const BookingDetailsScreen(bookingId: 'demo-booking'),
  ),
  ScreenPreviewEntry(
    id: 'booking_confirmation_screen',
    group: 'Bookings',
    title: 'Confirm booking',
    location: '/dev/preview/booking_confirmation_screen',
    builder: (context) => const BookingConfirmationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'booking_success_screen',
    group: 'Dialogs and alternative states',
    title: 'Booking confirmed',
    location: '/dev/preview/booking_success_screen',
    builder: (context) => const BookingSuccessScreen(),
  ),
  ScreenPreviewEntry(
    id: 'booking_conflict_screen',
    group: 'Dialogs and alternative states',
    title: 'Booking conflict',
    location: '/dev/preview/booking_conflict_screen',
    builder: (context) => const BookingConflictScreen(),
  ),
  ScreenPreviewEntry(
    id: 'upcoming_bookings_screen',
    group: 'Bookings',
    title: 'Upcoming bookings',
    location: '/dev/preview/upcoming_bookings_screen',
    builder: (context) => const UpcomingBookingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'active_bookings_screen',
    group: 'Bookings',
    title: 'Active bookings',
    location: '/dev/preview/active_bookings_screen',
    builder: (context) => const ActiveBookingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'past_bookings_screen',
    group: 'Bookings',
    title: 'Past bookings',
    location: '/dev/preview/past_bookings_screen',
    builder: (context) => const PastBookingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'cancel_booking_sheet',
    group: 'Dialogs and alternative states',
    title: 'Cancel booking',
    location: '/dev/preview/cancel_booking_sheet',
    builder: (context) => const CancelBookingSheet(),
  ),
  ScreenPreviewEntry(
    id: 'booking_expired_screen',
    group: 'Dialogs and alternative states',
    title: 'Booking expired',
    location: '/dev/preview/booking_expired_screen',
    builder: (context) => const BookingExpiredScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_reservations_screen',
    group: 'Administrator',
    title: 'Reservations',
    location: '/admin/reservations',
    builder: (context) => const AdminReservationsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_reservation_details_screen',
    group: 'Administrator',
    title: 'Reservation details',
    location: '/admin/reservations/demo-booking',
    builder: (context) =>
        const AdminReservationDetailsScreen(bookingId: 'demo-booking'),
  ),
  ScreenPreviewEntry(
    id: 'admin_booking_calendar_screen',
    group: 'Administrator',
    title: 'Booking calendar',
    location: '/dev/preview/admin_booking_calendar_screen',
    builder: (context) => const AdminBookingCalendarScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_cancel_reservation_screen',
    group: 'Dialogs and alternative states',
    title: 'Cancel reservation',
    location: '/dev/preview/admin_cancel_reservation_screen',
    builder: (context) => const AdminCancelReservationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'qr_ticket_screen',
    group: 'Bookings',
    title: 'QR ticket',
    location: '/driver/tickets/demo-booking',
    builder: (context) => const QrTicketScreen(bookingId: 'demo-booking'),
  ),
  ScreenPreviewEntry(
    id: 'ticket_details_screen',
    group: 'Bookings',
    title: 'Ticket details',
    location: '/dev/preview/ticket_details_screen',
    builder: (context) => const TicketDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'ticket_validated_screen',
    group: 'Dialogs and alternative states',
    title: 'Ticket validated',
    location: '/dev/preview/ticket_validated_screen',
    builder: (context) => const TicketValidatedScreen(),
  ),
  ScreenPreviewEntry(
    id: 'ticket_expired_screen',
    group: 'Dialogs and alternative states',
    title: 'Ticket expired',
    location: '/dev/preview/ticket_expired_screen',
    builder: (context) => const TicketExpiredScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_guidance_screen',
    group: 'Parking',
    title: 'Parking guidance',
    location: '/driver/guidance/demo-booking',
    builder: (context) =>
        const ParkingGuidanceScreen(bookingId: 'demo-booking'),
  ),
  ScreenPreviewEntry(
    id: 'arrival_instructions_screen',
    group: 'Parking',
    title: 'Arrival instructions',
    location: '/dev/preview/arrival_instructions_screen',
    builder: (context) => const ArrivalInstructionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'active_session_screen',
    group: 'Sessions',
    title: 'Active session',
    location: '/driver/sessions/demo-session',
    builder: (context) => const ActiveSessionScreen(sessionId: 'demo-session'),
  ),
  ScreenPreviewEntry(
    id: 'session_details_screen',
    group: 'Sessions',
    title: 'Session details',
    location: '/dev/preview/session_details_screen',
    builder: (context) => const SessionDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'extend_parking_screen',
    group: 'Sessions',
    title: 'Extend parking',
    location: '/dev/preview/extend_parking_screen',
    builder: (context) => const ExtendParkingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'overstay_warning_screen',
    group: 'Dialogs and alternative states',
    title: 'Overstay warning',
    location: '/dev/preview/overstay_warning_screen',
    builder: (context) => const OverstayWarningScreen(),
  ),
  ScreenPreviewEntry(
    id: 'session_completed_screen',
    group: 'Dialogs and alternative states',
    title: 'Session completed',
    location: '/dev/preview/session_completed_screen',
    builder: (context) => const SessionCompletedScreen(),
  ),
  ScreenPreviewEntry(
    id: 'exit_authorized_screen',
    group: 'Dialogs and alternative states',
    title: 'Exit authorized',
    location: '/dev/preview/exit_authorized_screen',
    builder: (context) => const ExitAuthorizedScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_parking_sessions_screen',
    group: 'Administrator',
    title: 'Parking sessions',
    location: '/admin/sessions',
    builder: (context) => const AdminParkingSessionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_session_details_screen',
    group: 'Administrator',
    title: 'Session details',
    location: '/admin/sessions/demo-session',
    builder: (context) =>
        const AdminSessionDetailsScreen(sessionId: 'demo-session'),
  ),
  ScreenPreviewEntry(
    id: 'admin_active_sessions_screen',
    group: 'Administrator',
    title: 'Active sessions',
    location: '/dev/preview/admin_active_sessions_screen',
    builder: (context) => const AdminActiveSessionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_completed_sessions_screen',
    group: 'Administrator',
    title: 'Completed sessions',
    location: '/dev/preview/admin_completed_sessions_screen',
    builder: (context) => const AdminCompletedSessionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_overstay_sessions_screen',
    group: 'Administrator',
    title: 'Overstay sessions',
    location: '/dev/preview/admin_overstay_sessions_screen',
    builder: (context) => const AdminOverstaySessionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_active_sessions_screen',
    group: 'Operator',
    title: 'Active sessions',
    location: '/operator/sessions',
    builder: (context) => const OperatorActiveSessionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_gate_control_screen',
    group: 'Administrator',
    title: 'Gate control',
    location: '/admin/gates',
    builder: (context) => const AdminGateControlScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_gate_logs_screen',
    group: 'Administrator',
    title: 'Gate logs',
    location: '/admin/gates/logs',
    builder: (context) => const AdminGateLogsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_entry_gate_screen',
    group: 'Administrator',
    title: 'Entry gate',
    location: '/dev/preview/admin_entry_gate_screen',
    builder: (context) => const AdminEntryGateScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_exit_gate_screen',
    group: 'Administrator',
    title: 'Exit gate',
    location: '/dev/preview/admin_exit_gate_screen',
    builder: (context) => const AdminExitGateScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_verify_ticket_screen',
    group: 'Administrator',
    title: 'Verify ticket',
    location: '/dev/preview/admin_verify_ticket_screen',
    builder: (context) => const AdminVerifyTicketScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_walk_in_vehicle_screen',
    group: 'Administrator',
    title: 'Walk-in vehicle',
    location: '/dev/preview/admin_walk_in_vehicle_screen',
    builder: (context) => const AdminWalkInVehicleScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_exit_validation_screen',
    group: 'Administrator',
    title: 'Exit validation',
    location: '/dev/preview/admin_exit_validation_screen',
    builder: (context) => const AdminExitValidationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_gate_control_screen',
    group: 'Operator',
    title: 'Gate control',
    location: '/operator/gates',
    builder: (context) => const OperatorGateControlScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_verify_ticket_screen',
    group: 'Operator',
    title: 'Verify ticket',
    location: '/operator/verify-ticket',
    builder: (context) => const OperatorVerifyTicketScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_walk_in_registration_screen',
    group: 'Operator',
    title: 'Walk-in registration',
    location: '/operator/walk-in',
    builder: (context) => const OperatorWalkInRegistrationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_exit_validation_screen',
    group: 'Operator',
    title: 'Exit validation',
    location: '/operator/exit-validation',
    builder: (context) => const OperatorExitValidationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'checkout_screen',
    group: 'Payments',
    title: 'Checkout',
    location: '/driver/checkout/demo-session',
    builder: (context) => const CheckoutScreen(sessionId: 'demo-session'),
  ),
  ScreenPreviewEntry(
    id: 'fee_breakdown_screen',
    group: 'Payments',
    title: 'Fee breakdown',
    location: '/dev/preview/fee_breakdown_screen',
    builder: (context) => const FeeBreakdownScreen(),
  ),
  ScreenPreviewEntry(
    id: 'billing_summary_screen',
    group: 'Payments',
    title: 'Billing summary',
    location: '/dev/preview/billing_summary_screen',
    builder: (context) => const BillingSummaryScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_pricing_rules_screen',
    group: 'Administrator',
    title: 'Pricing rules',
    location: '/admin/pricing',
    builder: (context) => const AdminPricingRulesScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_create_pricing_rule_screen',
    group: 'Administrator',
    title: 'Create pricing rule',
    location: '/admin/pricing/add',
    builder: (context) => const AdminCreatePricingRuleScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_pricing_rule_screen',
    group: 'Administrator',
    title: 'Edit pricing rule',
    location: '/dev/preview/admin_edit_pricing_rule_screen',
    builder: (context) => const AdminEditPricingRuleScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_pricing_preview_screen',
    group: 'Administrator',
    title: 'Pricing preview',
    location: '/dev/preview/admin_pricing_preview_screen',
    builder: (context) => const AdminPricingPreviewScreen(),
  ),
  ScreenPreviewEntry(
    id: 'payment_method_screen',
    group: 'Payments',
    title: 'Payment method',
    location: '/driver/payment/demo-session',
    builder: (context) => const PaymentMethodScreen(sessionId: 'demo-session'),
  ),
  ScreenPreviewEntry(
    id: 'payment_confirmation_screen',
    group: 'Payments',
    title: 'Confirm payment',
    location: '/dev/preview/payment_confirmation_screen',
    builder: (context) => const PaymentConfirmationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'payment_success_screen',
    group: 'Dialogs and alternative states',
    title: 'Payment successful',
    location: '/dev/preview/payment_success_screen',
    builder: (context) => const PaymentSuccessScreen(),
  ),
  ScreenPreviewEntry(
    id: 'payment_failed_screen',
    group: 'Dialogs and alternative states',
    title: 'Payment failed',
    location: '/dev/preview/payment_failed_screen',
    builder: (context) => const PaymentFailedScreen(),
  ),
  ScreenPreviewEntry(
    id: 'insufficient_balance_screen',
    group: 'Dialogs and alternative states',
    title: 'Insufficient balance',
    location: '/dev/preview/insufficient_balance_screen',
    builder: (context) => const InsufficientBalanceScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_transactions_screen',
    group: 'Administrator',
    title: 'Transactions',
    location: '/admin/transactions',
    builder: (context) => const AdminTransactionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_transaction_details_screen',
    group: 'Administrator',
    title: 'Transaction details',
    location: '/dev/preview/admin_transaction_details_screen',
    builder: (context) => const AdminTransactionDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_refund_screen',
    group: 'Administrator',
    title: 'Refund',
    location: '/dev/preview/admin_refund_screen',
    builder: (context) => const AdminRefundScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_payment_summary_screen',
    group: 'Administrator',
    title: 'Payment summary',
    location: '/dev/preview/admin_payment_summary_screen',
    builder: (context) => const AdminPaymentSummaryScreen(),
  ),
  ScreenPreviewEntry(
    id: 'wallet_screen',
    group: 'Wallet',
    title: 'Wallet',
    location: '/driver/wallet',
    builder: (context) => const WalletScreen(),
  ),
  ScreenPreviewEntry(
    id: 'add_demo_funds_screen',
    group: 'Wallet',
    title: 'Add demo funds',
    location: '/driver/wallet/top-up',
    builder: (context) => const AddDemoFundsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'wallet_transactions_screen',
    group: 'Wallet',
    title: 'Wallet transactions',
    location: '/dev/preview/wallet_transactions_screen',
    builder: (context) => const WalletTransactionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'wallet_transaction_details_screen',
    group: 'Wallet',
    title: 'Transaction details',
    location: '/dev/preview/wallet_transaction_details_screen',
    builder: (context) => const WalletTransactionDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'wallet_topup_success_screen',
    group: 'Dialogs and alternative states',
    title: 'Top-up successful',
    location: '/dev/preview/wallet_topup_success_screen',
    builder: (context) => const WalletTopupSuccessScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_receipt_screen',
    group: 'Payments',
    title: 'Receipt',
    location: '/driver/receipts/demo-receipt',
    builder: (context) => const ParkingReceiptScreen(receiptId: 'demo-receipt'),
  ),
  ScreenPreviewEntry(
    id: 'receipt_preview_screen',
    group: 'Payments',
    title: 'Receipt preview',
    location: '/dev/preview/receipt_preview_screen',
    builder: (context) => const ReceiptPreviewScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_history_screen',
    group: 'Driver',
    title: 'Parking history',
    location: '/driver/history',
    builder: (context) => const ParkingHistoryScreen(),
  ),
  ScreenPreviewEntry(
    id: 'history_details_screen',
    group: 'Driver',
    title: 'History details',
    location: '/dev/preview/history_details_screen',
    builder: (context) => const HistoryDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'parking_prediction_screen',
    group: 'Parking',
    title: 'Parking prediction',
    location: '/driver/prediction',
    builder: (context) => const ParkingPredictionScreen(),
  ),
  ScreenPreviewEntry(
    id: 'prediction_details_screen',
    group: 'Parking',
    title: 'Prediction details',
    location: '/dev/preview/prediction_details_screen',
    builder: (context) => const PredictionDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_prediction_dashboard_screen',
    group: 'Analytics',
    title: 'Prediction',
    location: '/admin/prediction',
    builder: (context) => const AdminPredictionDashboardScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_prediction_details_screen',
    group: 'Analytics',
    title: 'Prediction details',
    location: '/dev/preview/admin_prediction_details_screen',
    builder: (context) => const AdminPredictionDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_historical_data_screen',
    group: 'Analytics',
    title: 'Historical data',
    location: '/dev/preview/admin_historical_data_screen',
    builder: (context) => const AdminHistoricalDataScreen(),
  ),
  ScreenPreviewEntry(
    id: 'notifications_screen',
    group: 'Driver',
    title: 'Notifications',
    location: '/driver/notifications',
    builder: (context) => const NotificationsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'notification_details_screen',
    group: 'Driver',
    title: 'Notification details',
    location: '/dev/preview/notification_details_screen',
    builder: (context) => const NotificationDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'notification_preferences_screen',
    group: 'Settings',
    title: 'Notification preferences',
    location: '/dev/preview/notification_preferences_screen',
    builder: (context) => const NotificationPreferencesScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_notifications_screen',
    group: 'Administrator',
    title: 'Notifications',
    location: '/dev/preview/admin_notifications_screen',
    builder: (context) => const AdminNotificationsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'profile_screen',
    group: 'Profile',
    title: 'Profile',
    location: '/driver/profile',
    builder: (context) => const ProfileScreen(),
  ),
  ScreenPreviewEntry(
    id: 'edit_profile_screen',
    group: 'Profile',
    title: 'Edit profile',
    location: '/dev/preview/edit_profile_screen',
    builder: (context) => const EditProfileScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_profile_screen',
    group: 'Settings',
    title: 'Administrator profile',
    location: '/dev/preview/admin_profile_screen',
    builder: (context) => const AdminProfileScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_profile_screen',
    group: 'Settings',
    title: 'Edit administrator profile',
    location: '/dev/preview/admin_edit_profile_screen',
    builder: (context) => const AdminEditProfileScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_profile_screen',
    group: 'Operator',
    title: 'Operator profile',
    location: '/operator/profile',
    builder: (context) => const OperatorProfileScreen(),
  ),
  ScreenPreviewEntry(
    id: 'settings_screen',
    group: 'Settings',
    title: 'Settings',
    location: '/driver/settings',
    builder: (context) => const SettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'appearance_settings_screen',
    group: 'Settings',
    title: 'Appearance',
    location: '/dev/preview/appearance_settings_screen',
    builder: (context) => const AppearanceSettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'change_password_screen',
    group: 'Settings',
    title: 'Change password',
    location: '/dev/preview/change_password_screen',
    builder: (context) => const ChangePasswordScreen(),
  ),
  ScreenPreviewEntry(
    id: 'privacy_policy_screen',
    group: 'Settings',
    title: 'Privacy policy',
    location: '/dev/preview/privacy_policy_screen',
    builder: (context) => const PrivacyPolicyScreen(),
  ),
  ScreenPreviewEntry(
    id: 'terms_conditions_screen',
    group: 'Settings',
    title: 'Terms and conditions',
    location: '/dev/preview/terms_conditions_screen',
    builder: (context) => const TermsConditionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'about_screen',
    group: 'Settings',
    title: 'About SmartPark',
    location: '/dev/preview/about_screen',
    builder: (context) => const AboutScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_settings_screen',
    group: 'Settings',
    title: 'Administration settings',
    location: '/admin/settings',
    builder: (context) => const AdminSettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_security_settings_screen',
    group: 'Settings',
    title: 'Security settings',
    location: '/dev/preview/admin_security_settings_screen',
    builder: (context) => const AdminSecuritySettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_notification_settings_screen',
    group: 'Settings',
    title: 'Notification settings',
    location: '/dev/preview/admin_notification_settings_screen',
    builder: (context) => const AdminNotificationSettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_simulation_settings_screen',
    group: 'Settings',
    title: 'Simulation settings',
    location: '/dev/preview/admin_simulation_settings_screen',
    builder: (context) => const AdminSimulationSettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_audit_logs_screen',
    group: 'Administrator',
    title: 'Audit logs',
    location: '/admin/audit-logs',
    builder: (context) => const AdminAuditLogsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'help_support_screen',
    group: 'Driver',
    title: 'Help and support',
    location: '/driver/support',
    builder: (context) => const HelpSupportScreen(),
  ),
  ScreenPreviewEntry(
    id: 'faq_screen',
    group: 'Driver',
    title: 'FAQ',
    location: '/dev/preview/faq_screen',
    builder: (context) => const FaqScreen(),
  ),
  ScreenPreviewEntry(
    id: 'report_problem_screen',
    group: 'Driver',
    title: 'Report a problem',
    location: '/dev/preview/report_problem_screen',
    builder: (context) => const ReportProblemScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_dashboard_screen',
    group: 'Administrator',
    title: 'Dashboard',
    location: '/admin/dashboard',
    builder: (context) => const AdminDashboardScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_live_parking_screen',
    group: 'Administrator',
    title: 'Live parking',
    location: '/admin/live-parking',
    builder: (context) => const AdminLiveParkingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_system_overview_screen',
    group: 'Administrator',
    title: 'System overview',
    location: '/dev/preview/admin_system_overview_screen',
    builder: (context) => const AdminSystemOverviewScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_users_screen',
    group: 'Administrator',
    title: 'Users',
    location: '/admin/users',
    builder: (context) => const AdminUsersScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_user_details_screen',
    group: 'Administrator',
    title: 'User details',
    location: '/dev/preview/admin_user_details_screen',
    builder: (context) => const AdminUserDetailsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_add_user_screen',
    group: 'Administrator',
    title: 'Add user',
    location: '/dev/preview/admin_add_user_screen',
    builder: (context) => const AdminAddUserScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_edit_user_screen',
    group: 'Administrator',
    title: 'Edit user',
    location: '/dev/preview/admin_edit_user_screen',
    builder: (context) => const AdminEditUserScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_blocked_users_screen',
    group: 'Administrator',
    title: 'Blocked users',
    location: '/dev/preview/admin_blocked_users_screen',
    builder: (context) => const AdminBlockedUsersScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_roles_screen',
    group: 'Administrator',
    title: 'Roles',
    location: '/admin/roles',
    builder: (context) => const AdminRolesScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_permissions_screen',
    group: 'Administrator',
    title: 'Permissions',
    location: '/dev/preview/admin_permissions_screen',
    builder: (context) => const AdminPermissionsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_analytics_screen',
    group: 'Analytics',
    title: 'Analytics',
    location: '/admin/analytics',
    builder: (context) => const AdminAnalyticsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_occupancy_analytics_screen',
    group: 'Analytics',
    title: 'Occupancy analytics',
    location: '/dev/preview/admin_occupancy_analytics_screen',
    builder: (context) => const AdminOccupancyAnalyticsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_revenue_analytics_screen',
    group: 'Analytics',
    title: 'Revenue analytics',
    location: '/dev/preview/admin_revenue_analytics_screen',
    builder: (context) => const AdminRevenueAnalyticsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_slot_utilization_screen',
    group: 'Analytics',
    title: 'Slot utilization',
    location: '/dev/preview/admin_slot_utilization_screen',
    builder: (context) => const AdminSlotUtilizationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_peak_hours_screen',
    group: 'Analytics',
    title: 'Peak hours',
    location: '/dev/preview/admin_peak_hours_screen',
    builder: (context) => const AdminPeakHoursScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_reports_screen',
    group: 'Analytics',
    title: 'Reports',
    location: '/admin/reports',
    builder: (context) => const AdminReportsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_report_preview_screen',
    group: 'Analytics',
    title: 'Report preview',
    location: '/dev/preview/admin_report_preview_screen',
    builder: (context) => const AdminReportPreviewScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_export_history_screen',
    group: 'Analytics',
    title: 'Export history',
    location: '/dev/preview/admin_export_history_screen',
    builder: (context) => const AdminExportHistoryScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_sensor_health_screen',
    group: 'Sensor Health',
    title: 'Sensor health',
    location: '/admin/sensors',
    builder: (context) => const AdminSensorHealthScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_sensor_details_screen',
    group: 'Sensor Health',
    title: 'Sensor details',
    location: '/admin/sensors/demo-sensor',
    builder: (context) =>
        const AdminSensorDetailsScreen(sensorId: 'demo-sensor'),
  ),
  ScreenPreviewEntry(
    id: 'admin_sensor_diagnostics_screen',
    group: 'Sensor Health',
    title: 'Sensor diagnostics',
    location: '/dev/preview/admin_sensor_diagnostics_screen',
    builder: (context) => const AdminSensorDiagnosticsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_sensor_readings_screen',
    group: 'Sensor Health',
    title: 'Sensor readings',
    location: '/dev/preview/admin_sensor_readings_screen',
    builder: (context) => const AdminSensorReadingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_sensor_recalibration_screen',
    group: 'Sensor Health',
    title: 'Recalibrate sensor',
    location: '/dev/preview/admin_sensor_recalibration_screen',
    builder: (context) => const AdminSensorRecalibrationScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_sensor_alerts_screen',
    group: 'Operator',
    title: 'Sensor alerts',
    location: '/operator/alerts',
    builder: (context) => const OperatorSensorAlertsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_alerts_screen',
    group: 'Administrator',
    title: 'Alerts',
    location: '/admin/alerts',
    builder: (context) => const AdminAlertsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'admin_alert_details_screen',
    group: 'Administrator',
    title: 'Alert details',
    location: '/admin/alerts/demo-alert',
    builder: (context) => const AdminAlertDetailsScreen(alertId: 'demo-alert'),
  ),
  ScreenPreviewEntry(
    id: 'operator_dashboard_screen',
    group: 'Operator',
    title: 'Operator dashboard',
    location: '/operator/dashboard',
    builder: (context) => const OperatorDashboardScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_live_parking_screen',
    group: 'Operator',
    title: 'Live parking',
    location: '/operator/live-parking',
    builder: (context) => const OperatorLiveParkingScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_pending_arrivals_screen',
    group: 'Operator',
    title: 'Pending arrivals',
    location: '/operator/arrivals',
    builder: (context) => const OperatorPendingArrivalsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_simulator_screen',
    group: 'Operator',
    title: 'Simulator',
    location: '/operator/simulation',
    builder: (context) => const OperatorSimulatorScreen(),
  ),
  ScreenPreviewEntry(
    id: 'operator_activity_logs_screen',
    group: 'Operator',
    title: 'Activity logs',
    location: '/dev/preview/operator_activity_logs_screen',
    builder: (context) => const OperatorActivityLogsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_dashboard_screen',
    group: 'Simulation',
    title: 'Simulation',
    location: '/admin/simulation',
    builder: (context) => const SimulationDashboardScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_fullscreen_screen',
    group: 'Simulation',
    title: 'Fullscreen simulation',
    location: '/dev/preview/simulation_fullscreen_screen',
    builder: (context) => const SimulationFullscreenScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_scenarios_screen',
    group: 'Simulation',
    title: 'Scenarios',
    location: '/admin/simulation/scenarios',
    builder: (context) => const SimulationScenariosScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_settings_screen',
    group: 'Simulation',
    title: 'Simulation settings',
    location: '/admin/simulation/settings',
    builder: (context) => const SimulationSettingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_event_logs_screen',
    group: 'Simulation',
    title: 'Event logs',
    location: '/admin/simulation/logs',
    builder: (context) => const SimulationEventLogsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_sensor_readings_screen',
    group: 'Simulation',
    title: 'Sensor readings',
    location: '/dev/preview/simulation_sensor_readings_screen',
    builder: (context) => const SimulationSensorReadingsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_gate_events_screen',
    group: 'Simulation',
    title: 'Gate events',
    location: '/dev/preview/simulation_gate_events_screen',
    builder: (context) => const SimulationGateEventsScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_offline_queue_screen',
    group: 'Simulation',
    title: 'Offline queue',
    location: '/admin/simulation/offline-queue',
    builder: (context) => const SimulationOfflineQueueScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_vehicle_entry_screen',
    group: 'Simulation',
    title: 'Vehicle entry',
    location: '/dev/preview/simulation_vehicle_entry_screen',
    builder: (context) => const SimulationVehicleEntryScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_vehicle_exit_screen',
    group: 'Simulation',
    title: 'Vehicle exit',
    location: '/dev/preview/simulation_vehicle_exit_screen',
    builder: (context) => const SimulationVehicleExitScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_occupancy_screen',
    group: 'Simulation',
    title: 'Occupancy',
    location: '/dev/preview/simulation_occupancy_screen',
    builder: (context) => const SimulationOccupancyScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_full_capacity_screen',
    group: 'Simulation',
    title: 'Full capacity',
    location: '/dev/preview/simulation_full_capacity_screen',
    builder: (context) => const SimulationFullCapacityScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_sensor_failure_screen',
    group: 'Simulation',
    title: 'Sensor failure',
    location: '/dev/preview/simulation_sensor_failure_screen',
    builder: (context) => const SimulationSensorFailureScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_offline_screen',
    group: 'Simulation',
    title: 'Simulator offline',
    location: '/dev/preview/simulation_offline_screen',
    builder: (context) => const SimulationOfflineScreen(),
  ),
  ScreenPreviewEntry(
    id: 'simulation_reconnection_screen',
    group: 'Simulation',
    title: 'Reconnection',
    location: '/dev/preview/simulation_reconnection_screen',
    builder: (context) => const SimulationReconnectionScreen(),
  ),
];

ScreenPreviewEntry? screenById(String id) {
  for (final entry in screenPreviewEntries) {
    if (entry.id == id) {
      return entry;
    }
  }
  return null;
}
