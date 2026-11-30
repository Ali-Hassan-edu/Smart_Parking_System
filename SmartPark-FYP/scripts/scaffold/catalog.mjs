/**
 * Screen catalog for the Phase 1 scaffold.
 * Tuple: [path under lib/, class, feature, title, gallery group, route, shell]
 * shell: '' | 'driver' | 'admin' | 'operator'
 */

export const demoIds = {
  facilityId: 'demo-facility',
  slotId: 'demo-slot',
  vehicleId: 'demo-vehicle',
  bookingId: 'demo-booking',
  sessionId: 'demo-session',
  receiptId: 'demo-receipt',
  sensorId: 'demo-sensor',
  alertId: 'demo-alert',
};

function s(path, className, feature, title, group, route = '', shell = '') {
  return { path, className, feature, title, group, route, shell };
}

export const screens = [
  s('features/splash/presentation/screens/splash_screen.dart', 'SplashScreen', 'Splash', 'SmartPark', 'Authentication', '/splash'),
  s('features/onboarding/presentation/screens/onboarding_screen.dart', 'OnboardingScreen', 'Onboarding', 'Welcome', 'Authentication', '/onboarding'),
  s('features/onboarding/presentation/screens/onboarding_find_parking_screen.dart', 'OnboardingFindParkingScreen', 'Onboarding', 'Find parking', 'Authentication'),
  s('features/onboarding/presentation/screens/onboarding_reservation_screen.dart', 'OnboardingReservationScreen', 'Onboarding', 'Reserve a slot', 'Authentication'),
  s('features/onboarding/presentation/screens/onboarding_payment_screen.dart', 'OnboardingPaymentScreen', 'Onboarding', 'Pay in the app', 'Authentication'),

  s('features/authentication/presentation/screens/login_screen.dart', 'LoginScreen', 'Authentication', 'Login', 'Authentication', '/login'),
  s('features/authentication/presentation/screens/register_screen.dart', 'RegisterScreen', 'Authentication', 'Create account', 'Authentication', '/register'),
  s('features/authentication/presentation/screens/forgot_password_screen.dart', 'ForgotPasswordScreen', 'Authentication', 'Forgot password', 'Authentication', '/forgot-password'),
  s('features/authentication/presentation/screens/otp_verification_screen.dart', 'OtpVerificationScreen', 'Authentication', 'Verify code', 'Authentication', '/verify-otp'),
  s('features/authentication/presentation/screens/reset_password_screen.dart', 'ResetPasswordScreen', 'Authentication', 'Reset password', 'Authentication', '/reset-password'),
  s('features/authentication/presentation/screens/authentication_success_screen.dart', 'AuthenticationSuccessScreen', 'Authentication', 'Account ready', 'Dialogs and alternative states'),
  s('features/authentication/presentation/screens/admin_login_screen.dart', 'AdminLoginScreen', 'Authentication', 'Administrator login', 'Administrator', '/admin/login'),

  s('features/driver_dashboard/presentation/screens/driver_home_screen.dart', 'DriverHomeScreen', 'Driver', 'Home', 'Driver', '/driver/home', 'driver'),
  s('features/driver_dashboard/presentation/screens/guest_home_screen.dart', 'GuestHomeScreen', 'Driver', 'Guest home', 'Driver'),

  s('features/facilities/presentation/screens/parking_discovery_screen.dart', 'ParkingDiscoveryScreen', 'Facilities', 'Find parking', 'Parking', '/driver/parking', 'driver'),
  s('features/facilities/presentation/screens/parking_facility_list_screen.dart', 'ParkingFacilityListScreen', 'Facilities', 'Facilities', 'Parking', '/driver/facilities', 'driver'),
  s('features/facilities/presentation/screens/parking_facility_details_screen.dart', 'ParkingFacilityDetailsScreen', 'Facilities', 'Facility details', 'Parking', '/driver/facilities/:facilityId', 'driver'),
  s('features/facilities/presentation/screens/parking_search_screen.dart', 'ParkingSearchScreen', 'Facilities', 'Search parking', 'Parking'),
  s('features/facilities/presentation/screens/parking_filter_sheet.dart', 'ParkingFilterSheet', 'Facilities', 'Filter parking', 'Dialogs and alternative states'),
  s('features/facilities/presentation/screens/parking_full_screen.dart', 'ParkingFullScreen', 'Facilities', 'Parking full', 'Dialogs and alternative states'),
  s('features/facilities/presentation/screens/admin_facilities_screen.dart', 'AdminFacilitiesScreen', 'Facilities', 'Facilities', 'Administrator', '/admin/facilities', 'admin'),
  s('features/facilities/presentation/screens/admin_add_facility_screen.dart', 'AdminAddFacilityScreen', 'Facilities', 'Add facility', 'Administrator', '/admin/facilities/add', 'admin'),
  s('features/facilities/presentation/screens/admin_edit_facility_screen.dart', 'AdminEditFacilityScreen', 'Facilities', 'Edit facility', 'Administrator'),
  s('features/facilities/presentation/screens/admin_facility_details_screen.dart', 'AdminFacilityDetailsScreen', 'Facilities', 'Facility details', 'Administrator', '/admin/facilities/:facilityId', 'admin'),

  s('features/floors/presentation/screens/admin_floors_screen.dart', 'AdminFloorsScreen', 'Floors', 'Floors', 'Administrator', '/admin/floors', 'admin'),
  s('features/floors/presentation/screens/admin_add_floor_screen.dart', 'AdminAddFloorScreen', 'Floors', 'Add floor', 'Administrator'),
  s('features/floors/presentation/screens/admin_edit_floor_screen.dart', 'AdminEditFloorScreen', 'Floors', 'Edit floor', 'Administrator'),

  s('features/zones/presentation/screens/admin_zones_screen.dart', 'AdminZonesScreen', 'Zones', 'Zones', 'Administrator', '/admin/zones', 'admin'),
  s('features/zones/presentation/screens/admin_add_zone_screen.dart', 'AdminAddZoneScreen', 'Zones', 'Add zone', 'Administrator'),
  s('features/zones/presentation/screens/admin_edit_zone_screen.dart', 'AdminEditZoneScreen', 'Zones', 'Edit zone', 'Administrator'),

  s('features/parking/presentation/screens/live_parking_map_screen.dart', 'LiveParkingMapScreen', 'Parking', 'Live map', 'Parking', '/driver/parking-map/:facilityId', 'driver'),
  s('features/parking/presentation/screens/parking_slot_details_screen.dart', 'ParkingSlotDetailsScreen', 'Parking', 'Slot details', 'Parking', '/driver/slots/:slotId', 'driver'),
  s('features/parking/presentation/screens/parking_slot_selection_screen.dart', 'ParkingSlotSelectionScreen', 'Parking', 'Select a slot', 'Parking'),
  s('features/parking/presentation/screens/parking_slot_unavailable_screen.dart', 'ParkingSlotUnavailableScreen', 'Parking', 'Slot unavailable', 'Dialogs and alternative states'),
  s('features/parking/presentation/screens/parking_map_offline_screen.dart', 'ParkingMapOfflineScreen', 'Parking', 'Map offline', 'Dialogs and alternative states'),
  s('features/parking/presentation/screens/admin_parking_slots_screen.dart', 'AdminParkingSlotsScreen', 'Parking', 'Parking slots', 'Administrator', '/admin/slots', 'admin'),
  s('features/parking/presentation/screens/admin_add_slot_screen.dart', 'AdminAddSlotScreen', 'Parking', 'Add slot', 'Administrator', '/admin/slots/add', 'admin'),
  s('features/parking/presentation/screens/admin_edit_slot_screen.dart', 'AdminEditSlotScreen', 'Parking', 'Edit slot', 'Administrator'),
  s('features/parking/presentation/screens/admin_slot_details_screen.dart', 'AdminSlotDetailsScreen', 'Parking', 'Slot details', 'Administrator', '/admin/slots/:slotId', 'admin'),
  s('features/parking/presentation/screens/admin_slot_status_screen.dart', 'AdminSlotStatusScreen', 'Parking', 'Slot status', 'Administrator'),

  s('features/layout_editor/presentation/screens/admin_layout_editor_screen.dart', 'AdminLayoutEditorScreen', 'Layout editor', 'Layout editor', 'Administrator', '/admin/layout-editor', 'admin'),
  s('features/layout_editor/presentation/screens/admin_layout_preview_screen.dart', 'AdminLayoutPreviewScreen', 'Layout editor', 'Layout preview', 'Administrator'),
  s('features/layout_editor/presentation/screens/admin_layout_settings_screen.dart', 'AdminLayoutSettingsScreen', 'Layout editor', 'Layout settings', 'Administrator'),

  s('features/vehicles/presentation/screens/my_vehicles_screen.dart', 'MyVehiclesScreen', 'Vehicles', 'My vehicles', 'Driver', '/driver/vehicles', 'driver'),
  s('features/vehicles/presentation/screens/add_vehicle_screen.dart', 'AddVehicleScreen', 'Vehicles', 'Add vehicle', 'Driver', '/driver/vehicles/add', 'driver'),
  s('features/vehicles/presentation/screens/edit_vehicle_screen.dart', 'EditVehicleScreen', 'Vehicles', 'Edit vehicle', 'Driver', '/driver/vehicles/:vehicleId/edit', 'driver'),
  s('features/vehicles/presentation/screens/vehicle_details_screen.dart', 'VehicleDetailsScreen', 'Vehicles', 'Vehicle details', 'Driver'),
  s('features/vehicles/presentation/screens/vehicle_selection_screen.dart', 'VehicleSelectionScreen', 'Vehicles', 'Select vehicle', 'Driver'),

  s('features/bookings/presentation/screens/my_bookings_screen.dart', 'MyBookingsScreen', 'Bookings', 'My bookings', 'Bookings', '/driver/bookings', 'driver'),
  s('features/bookings/presentation/screens/create_booking_screen.dart', 'CreateBookingScreen', 'Bookings', 'Create booking', 'Bookings', '/driver/bookings/create', 'driver'),
  s('features/bookings/presentation/screens/review_booking_screen.dart', 'ReviewBookingScreen', 'Bookings', 'Review booking', 'Bookings', '/driver/bookings/review', 'driver'),
  s('features/bookings/presentation/screens/booking_details_screen.dart', 'BookingDetailsScreen', 'Bookings', 'Booking details', 'Bookings', '/driver/bookings/:bookingId', 'driver'),
  s('features/bookings/presentation/screens/booking_confirmation_screen.dart', 'BookingConfirmationScreen', 'Bookings', 'Confirm booking', 'Bookings'),
  s('features/bookings/presentation/screens/booking_success_screen.dart', 'BookingSuccessScreen', 'Bookings', 'Booking confirmed', 'Dialogs and alternative states'),
  s('features/bookings/presentation/screens/booking_conflict_screen.dart', 'BookingConflictScreen', 'Bookings', 'Booking conflict', 'Dialogs and alternative states'),
  s('features/bookings/presentation/screens/upcoming_bookings_screen.dart', 'UpcomingBookingsScreen', 'Bookings', 'Upcoming bookings', 'Bookings'),
  s('features/bookings/presentation/screens/active_bookings_screen.dart', 'ActiveBookingsScreen', 'Bookings', 'Active bookings', 'Bookings'),
  s('features/bookings/presentation/screens/past_bookings_screen.dart', 'PastBookingsScreen', 'Bookings', 'Past bookings', 'Bookings'),
  s('features/bookings/presentation/screens/cancel_booking_sheet.dart', 'CancelBookingSheet', 'Bookings', 'Cancel booking', 'Dialogs and alternative states'),
  s('features/bookings/presentation/screens/booking_expired_screen.dart', 'BookingExpiredScreen', 'Bookings', 'Booking expired', 'Dialogs and alternative states'),
  s('features/bookings/presentation/screens/admin_reservations_screen.dart', 'AdminReservationsScreen', 'Bookings', 'Reservations', 'Administrator', '/admin/reservations', 'admin'),
  s('features/bookings/presentation/screens/admin_reservation_details_screen.dart', 'AdminReservationDetailsScreen', 'Bookings', 'Reservation details', 'Administrator', '/admin/reservations/:bookingId', 'admin'),
  s('features/bookings/presentation/screens/admin_booking_calendar_screen.dart', 'AdminBookingCalendarScreen', 'Bookings', 'Booking calendar', 'Administrator'),
  s('features/bookings/presentation/screens/admin_cancel_reservation_screen.dart', 'AdminCancelReservationScreen', 'Bookings', 'Cancel reservation', 'Dialogs and alternative states'),

  s('features/tickets/presentation/screens/qr_ticket_screen.dart', 'QrTicketScreen', 'Tickets', 'QR ticket', 'Bookings', '/driver/tickets/:bookingId', 'driver'),
  s('features/tickets/presentation/screens/ticket_details_screen.dart', 'TicketDetailsScreen', 'Tickets', 'Ticket details', 'Bookings'),
  s('features/tickets/presentation/screens/ticket_validated_screen.dart', 'TicketValidatedScreen', 'Tickets', 'Ticket validated', 'Dialogs and alternative states'),
  s('features/tickets/presentation/screens/ticket_expired_screen.dart', 'TicketExpiredScreen', 'Tickets', 'Ticket expired', 'Dialogs and alternative states'),

  s('features/guidance/presentation/screens/parking_guidance_screen.dart', 'ParkingGuidanceScreen', 'Guidance', 'Parking guidance', 'Parking', '/driver/guidance/:bookingId', 'driver'),
  s('features/guidance/presentation/screens/arrival_instructions_screen.dart', 'ArrivalInstructionsScreen', 'Guidance', 'Arrival instructions', 'Parking'),

  s('features/sessions/presentation/screens/active_session_screen.dart', 'ActiveSessionScreen', 'Sessions', 'Active session', 'Sessions', '/driver/sessions/:sessionId', 'driver'),
  s('features/sessions/presentation/screens/session_details_screen.dart', 'SessionDetailsScreen', 'Sessions', 'Session details', 'Sessions'),
  s('features/sessions/presentation/screens/extend_parking_screen.dart', 'ExtendParkingScreen', 'Sessions', 'Extend parking', 'Sessions'),
  s('features/sessions/presentation/screens/overstay_warning_screen.dart', 'OverstayWarningScreen', 'Sessions', 'Overstay warning', 'Dialogs and alternative states'),
  s('features/sessions/presentation/screens/session_completed_screen.dart', 'SessionCompletedScreen', 'Sessions', 'Session completed', 'Dialogs and alternative states'),
  s('features/sessions/presentation/screens/exit_authorized_screen.dart', 'ExitAuthorizedScreen', 'Sessions', 'Exit authorized', 'Dialogs and alternative states'),
  s('features/sessions/presentation/screens/admin_parking_sessions_screen.dart', 'AdminParkingSessionsScreen', 'Sessions', 'Parking sessions', 'Administrator', '/admin/sessions', 'admin'),
  s('features/sessions/presentation/screens/admin_session_details_screen.dart', 'AdminSessionDetailsScreen', 'Sessions', 'Session details', 'Administrator', '/admin/sessions/:sessionId', 'admin'),
  s('features/sessions/presentation/screens/admin_active_sessions_screen.dart', 'AdminActiveSessionsScreen', 'Sessions', 'Active sessions', 'Administrator'),
  s('features/sessions/presentation/screens/admin_completed_sessions_screen.dart', 'AdminCompletedSessionsScreen', 'Sessions', 'Completed sessions', 'Administrator'),
  s('features/sessions/presentation/screens/admin_overstay_sessions_screen.dart', 'AdminOverstaySessionsScreen', 'Sessions', 'Overstay sessions', 'Administrator'),
  s('features/sessions/presentation/screens/operator_active_sessions_screen.dart', 'OperatorActiveSessionsScreen', 'Sessions', 'Active sessions', 'Operator', '/operator/sessions', 'operator'),

  s('features/gate_control/presentation/screens/admin_gate_control_screen.dart', 'AdminGateControlScreen', 'Gate control', 'Gate control', 'Administrator', '/admin/gates', 'admin'),
  s('features/gate_control/presentation/screens/admin_gate_logs_screen.dart', 'AdminGateLogsScreen', 'Gate control', 'Gate logs', 'Administrator', '/admin/gates/logs', 'admin'),
  s('features/gate_control/presentation/screens/admin_entry_gate_screen.dart', 'AdminEntryGateScreen', 'Gate control', 'Entry gate', 'Administrator'),
  s('features/gate_control/presentation/screens/admin_exit_gate_screen.dart', 'AdminExitGateScreen', 'Gate control', 'Exit gate', 'Administrator'),
  s('features/gate_control/presentation/screens/admin_verify_ticket_screen.dart', 'AdminVerifyTicketScreen', 'Gate control', 'Verify ticket', 'Administrator'),
  s('features/gate_control/presentation/screens/admin_walk_in_vehicle_screen.dart', 'AdminWalkInVehicleScreen', 'Gate control', 'Walk-in vehicle', 'Administrator'),
  s('features/gate_control/presentation/screens/admin_exit_validation_screen.dart', 'AdminExitValidationScreen', 'Gate control', 'Exit validation', 'Administrator'),
  s('features/gate_control/presentation/screens/operator_gate_control_screen.dart', 'OperatorGateControlScreen', 'Gate control', 'Gate control', 'Operator', '/operator/gates', 'operator'),
  s('features/gate_control/presentation/screens/operator_verify_ticket_screen.dart', 'OperatorVerifyTicketScreen', 'Gate control', 'Verify ticket', 'Operator', '/operator/verify-ticket', 'operator'),
  s('features/gate_control/presentation/screens/operator_walk_in_registration_screen.dart', 'OperatorWalkInRegistrationScreen', 'Gate control', 'Walk-in registration', 'Operator', '/operator/walk-in', 'operator'),
  s('features/gate_control/presentation/screens/operator_exit_validation_screen.dart', 'OperatorExitValidationScreen', 'Gate control', 'Exit validation', 'Operator', '/operator/exit-validation', 'operator'),

  s('features/billing/presentation/screens/checkout_screen.dart', 'CheckoutScreen', 'Billing', 'Checkout', 'Payments', '/driver/checkout/:sessionId', 'driver'),
  s('features/billing/presentation/screens/fee_breakdown_screen.dart', 'FeeBreakdownScreen', 'Billing', 'Fee breakdown', 'Payments'),
  s('features/billing/presentation/screens/billing_summary_screen.dart', 'BillingSummaryScreen', 'Billing', 'Billing summary', 'Payments'),
  s('features/billing/presentation/screens/admin_pricing_rules_screen.dart', 'AdminPricingRulesScreen', 'Billing', 'Pricing rules', 'Administrator', '/admin/pricing', 'admin'),
  s('features/billing/presentation/screens/admin_create_pricing_rule_screen.dart', 'AdminCreatePricingRuleScreen', 'Billing', 'Create pricing rule', 'Administrator', '/admin/pricing/add', 'admin'),
  s('features/billing/presentation/screens/admin_edit_pricing_rule_screen.dart', 'AdminEditPricingRuleScreen', 'Billing', 'Edit pricing rule', 'Administrator'),
  s('features/billing/presentation/screens/admin_pricing_preview_screen.dart', 'AdminPricingPreviewScreen', 'Billing', 'Pricing preview', 'Administrator'),

  s('features/payments/presentation/screens/payment_method_screen.dart', 'PaymentMethodScreen', 'Payments', 'Payment method', 'Payments', '/driver/payment/:sessionId', 'driver'),
  s('features/payments/presentation/screens/payment_confirmation_screen.dart', 'PaymentConfirmationScreen', 'Payments', 'Confirm payment', 'Payments'),
  s('features/payments/presentation/screens/payment_success_screen.dart', 'PaymentSuccessScreen', 'Payments', 'Payment successful', 'Dialogs and alternative states'),
  s('features/payments/presentation/screens/payment_failed_screen.dart', 'PaymentFailedScreen', 'Payments', 'Payment failed', 'Dialogs and alternative states'),
  s('features/payments/presentation/screens/insufficient_balance_screen.dart', 'InsufficientBalanceScreen', 'Payments', 'Insufficient balance', 'Dialogs and alternative states'),
  s('features/payments/presentation/screens/admin_transactions_screen.dart', 'AdminTransactionsScreen', 'Payments', 'Transactions', 'Administrator', '/admin/transactions', 'admin'),
  s('features/payments/presentation/screens/admin_transaction_details_screen.dart', 'AdminTransactionDetailsScreen', 'Payments', 'Transaction details', 'Administrator'),
  s('features/payments/presentation/screens/admin_refund_screen.dart', 'AdminRefundScreen', 'Payments', 'Refund', 'Administrator'),
  s('features/payments/presentation/screens/admin_payment_summary_screen.dart', 'AdminPaymentSummaryScreen', 'Payments', 'Payment summary', 'Administrator'),

  s('features/wallet/presentation/screens/wallet_screen.dart', 'WalletScreen', 'Wallet', 'Wallet', 'Wallet', '/driver/wallet', 'driver'),
  s('features/wallet/presentation/screens/add_demo_funds_screen.dart', 'AddDemoFundsScreen', 'Wallet', 'Add demo funds', 'Wallet', '/driver/wallet/top-up', 'driver'),
  s('features/wallet/presentation/screens/wallet_transactions_screen.dart', 'WalletTransactionsScreen', 'Wallet', 'Wallet transactions', 'Wallet'),
  s('features/wallet/presentation/screens/wallet_transaction_details_screen.dart', 'WalletTransactionDetailsScreen', 'Wallet', 'Transaction details', 'Wallet'),
  s('features/wallet/presentation/screens/wallet_topup_success_screen.dart', 'WalletTopupSuccessScreen', 'Wallet', 'Top-up successful', 'Dialogs and alternative states'),

  s('features/receipts/presentation/screens/parking_receipt_screen.dart', 'ParkingReceiptScreen', 'Receipts', 'Receipt', 'Payments', '/driver/receipts/:receiptId', 'driver'),
  s('features/receipts/presentation/screens/receipt_preview_screen.dart', 'ReceiptPreviewScreen', 'Receipts', 'Receipt preview', 'Payments'),
  s('features/history/presentation/screens/parking_history_screen.dart', 'ParkingHistoryScreen', 'History', 'Parking history', 'Driver', '/driver/history', 'driver'),
  s('features/history/presentation/screens/history_details_screen.dart', 'HistoryDetailsScreen', 'History', 'History details', 'Driver'),

  s('features/prediction/presentation/screens/parking_prediction_screen.dart', 'ParkingPredictionScreen', 'Prediction', 'Parking prediction', 'Parking', '/driver/prediction', 'driver'),
  s('features/prediction/presentation/screens/prediction_details_screen.dart', 'PredictionDetailsScreen', 'Prediction', 'Prediction details', 'Parking'),
  s('features/prediction/presentation/screens/admin_prediction_dashboard_screen.dart', 'AdminPredictionDashboardScreen', 'Prediction', 'Prediction', 'Analytics', '/admin/prediction', 'admin'),
  s('features/prediction/presentation/screens/admin_prediction_details_screen.dart', 'AdminPredictionDetailsScreen', 'Prediction', 'Prediction details', 'Analytics'),
  s('features/prediction/presentation/screens/admin_historical_data_screen.dart', 'AdminHistoricalDataScreen', 'Prediction', 'Historical data', 'Analytics'),

  s('features/notifications/presentation/screens/notifications_screen.dart', 'NotificationsScreen', 'Notifications', 'Notifications', 'Driver', '/driver/notifications', 'driver'),
  s('features/notifications/presentation/screens/notification_details_screen.dart', 'NotificationDetailsScreen', 'Notifications', 'Notification details', 'Driver'),
  s('features/notifications/presentation/screens/notification_preferences_screen.dart', 'NotificationPreferencesScreen', 'Notifications', 'Notification preferences', 'Settings'),
  s('features/notifications/presentation/screens/admin_notifications_screen.dart', 'AdminNotificationsScreen', 'Notifications', 'Notifications', 'Administrator'),

  s('features/profile/presentation/screens/profile_screen.dart', 'ProfileScreen', 'Profile', 'Profile', 'Profile', '/driver/profile', 'driver'),
  s('features/profile/presentation/screens/edit_profile_screen.dart', 'EditProfileScreen', 'Profile', 'Edit profile', 'Profile'),
  s('features/profile/presentation/screens/admin_profile_screen.dart', 'AdminProfileScreen', 'Profile', 'Administrator profile', 'Settings'),
  s('features/profile/presentation/screens/admin_edit_profile_screen.dart', 'AdminEditProfileScreen', 'Profile', 'Edit administrator profile', 'Settings'),
  s('features/profile/presentation/screens/operator_profile_screen.dart', 'OperatorProfileScreen', 'Profile', 'Operator profile', 'Operator', '/operator/profile', 'operator'),

  s('features/settings/presentation/screens/settings_screen.dart', 'SettingsScreen', 'Settings', 'Settings', 'Settings', '/driver/settings', 'driver'),
  s('features/settings/presentation/screens/appearance_settings_screen.dart', 'AppearanceSettingsScreen', 'Settings', 'Appearance', 'Settings'),
  s('features/settings/presentation/screens/change_password_screen.dart', 'ChangePasswordScreen', 'Settings', 'Change password', 'Settings'),
  s('features/settings/presentation/screens/privacy_policy_screen.dart', 'PrivacyPolicyScreen', 'Settings', 'Privacy policy', 'Settings'),
  s('features/settings/presentation/screens/terms_conditions_screen.dart', 'TermsConditionsScreen', 'Settings', 'Terms and conditions', 'Settings'),
  s('features/settings/presentation/screens/about_screen.dart', 'AboutScreen', 'Settings', 'About SmartPark', 'Settings'),
  s('features/settings/presentation/screens/admin_settings_screen.dart', 'AdminSettingsScreen', 'Settings', 'Administration settings', 'Settings', '/admin/settings', 'admin'),
  s('features/settings/presentation/screens/admin_security_settings_screen.dart', 'AdminSecuritySettingsScreen', 'Settings', 'Security settings', 'Settings'),
  s('features/settings/presentation/screens/admin_notification_settings_screen.dart', 'AdminNotificationSettingsScreen', 'Settings', 'Notification settings', 'Settings'),
  s('features/settings/presentation/screens/admin_simulation_settings_screen.dart', 'AdminSimulationSettingsScreen', 'Settings', 'Simulation settings', 'Settings'),
  s('features/settings/presentation/screens/admin_audit_logs_screen.dart', 'AdminAuditLogsScreen', 'Settings', 'Audit logs', 'Administrator', '/admin/audit-logs', 'admin'),

  s('features/support/presentation/screens/help_support_screen.dart', 'HelpSupportScreen', 'Support', 'Help and support', 'Driver', '/driver/support', 'driver'),
  s('features/support/presentation/screens/faq_screen.dart', 'FaqScreen', 'Support', 'FAQ', 'Driver'),
  s('features/support/presentation/screens/report_problem_screen.dart', 'ReportProblemScreen', 'Support', 'Report a problem', 'Driver'),

  s('features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart', 'AdminDashboardScreen', 'Administration', 'Dashboard', 'Administrator', '/admin/dashboard', 'admin'),
  s('features/admin_dashboard/presentation/screens/admin_live_parking_screen.dart', 'AdminLiveParkingScreen', 'Administration', 'Live parking', 'Administrator', '/admin/live-parking', 'admin'),
  s('features/admin_dashboard/presentation/screens/admin_system_overview_screen.dart', 'AdminSystemOverviewScreen', 'Administration', 'System overview', 'Administrator'),

  s('features/users/presentation/screens/admin_users_screen.dart', 'AdminUsersScreen', 'Users', 'Users', 'Administrator', '/admin/users', 'admin'),
  s('features/users/presentation/screens/admin_user_details_screen.dart', 'AdminUserDetailsScreen', 'Users', 'User details', 'Administrator'),
  s('features/users/presentation/screens/admin_add_user_screen.dart', 'AdminAddUserScreen', 'Users', 'Add user', 'Administrator'),
  s('features/users/presentation/screens/admin_edit_user_screen.dart', 'AdminEditUserScreen', 'Users', 'Edit user', 'Administrator'),
  s('features/users/presentation/screens/admin_blocked_users_screen.dart', 'AdminBlockedUsersScreen', 'Users', 'Blocked users', 'Administrator'),
  s('features/roles/presentation/screens/admin_roles_screen.dart', 'AdminRolesScreen', 'Roles', 'Roles', 'Administrator', '/admin/roles', 'admin'),
  s('features/roles/presentation/screens/admin_permissions_screen.dart', 'AdminPermissionsScreen', 'Roles', 'Permissions', 'Administrator'),

  s('features/analytics/presentation/screens/admin_analytics_screen.dart', 'AdminAnalyticsScreen', 'Analytics', 'Analytics', 'Analytics', '/admin/analytics', 'admin'),
  s('features/analytics/presentation/screens/admin_occupancy_analytics_screen.dart', 'AdminOccupancyAnalyticsScreen', 'Analytics', 'Occupancy analytics', 'Analytics'),
  s('features/analytics/presentation/screens/admin_revenue_analytics_screen.dart', 'AdminRevenueAnalyticsScreen', 'Analytics', 'Revenue analytics', 'Analytics'),
  s('features/analytics/presentation/screens/admin_slot_utilization_screen.dart', 'AdminSlotUtilizationScreen', 'Analytics', 'Slot utilization', 'Analytics'),
  s('features/analytics/presentation/screens/admin_peak_hours_screen.dart', 'AdminPeakHoursScreen', 'Analytics', 'Peak hours', 'Analytics'),
  s('features/reports/presentation/screens/admin_reports_screen.dart', 'AdminReportsScreen', 'Reports', 'Reports', 'Analytics', '/admin/reports', 'admin'),
  s('features/reports/presentation/screens/admin_report_preview_screen.dart', 'AdminReportPreviewScreen', 'Reports', 'Report preview', 'Analytics'),
  s('features/reports/presentation/screens/admin_export_history_screen.dart', 'AdminExportHistoryScreen', 'Reports', 'Export history', 'Analytics'),

  s('features/device_health/presentation/screens/admin_sensor_health_screen.dart', 'AdminSensorHealthScreen', 'Device health', 'Sensor health', 'Sensor Health', '/admin/sensors', 'admin'),
  s('features/device_health/presentation/screens/admin_sensor_details_screen.dart', 'AdminSensorDetailsScreen', 'Device health', 'Sensor details', 'Sensor Health', '/admin/sensors/:sensorId', 'admin'),
  s('features/device_health/presentation/screens/admin_sensor_diagnostics_screen.dart', 'AdminSensorDiagnosticsScreen', 'Device health', 'Sensor diagnostics', 'Sensor Health'),
  s('features/device_health/presentation/screens/admin_sensor_readings_screen.dart', 'AdminSensorReadingsScreen', 'Device health', 'Sensor readings', 'Sensor Health'),
  s('features/device_health/presentation/screens/admin_sensor_recalibration_screen.dart', 'AdminSensorRecalibrationScreen', 'Device health', 'Recalibrate sensor', 'Sensor Health'),
  s('features/device_health/presentation/screens/operator_sensor_alerts_screen.dart', 'OperatorSensorAlertsScreen', 'Device health', 'Sensor alerts', 'Operator', '/operator/alerts', 'operator'),
  s('features/alerts/presentation/screens/admin_alerts_screen.dart', 'AdminAlertsScreen', 'Alerts', 'Alerts', 'Administrator', '/admin/alerts', 'admin'),
  s('features/alerts/presentation/screens/admin_alert_details_screen.dart', 'AdminAlertDetailsScreen', 'Alerts', 'Alert details', 'Administrator', '/admin/alerts/:alertId', 'admin'),

  s('features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart', 'OperatorDashboardScreen', 'Operator', 'Operator dashboard', 'Operator', '/operator/dashboard', 'operator'),
  s('features/operator_dashboard/presentation/screens/operator_live_parking_screen.dart', 'OperatorLiveParkingScreen', 'Operator', 'Live parking', 'Operator', '/operator/live-parking', 'operator'),
  s('features/operator_dashboard/presentation/screens/operator_pending_arrivals_screen.dart', 'OperatorPendingArrivalsScreen', 'Operator', 'Pending arrivals', 'Operator', '/operator/arrivals', 'operator'),
  s('features/operator_dashboard/presentation/screens/operator_simulator_screen.dart', 'OperatorSimulatorScreen', 'Operator', 'Simulator', 'Operator', '/operator/simulation', 'operator'),
  s('features/operator_dashboard/presentation/screens/operator_activity_logs_screen.dart', 'OperatorActivityLogsScreen', 'Operator', 'Activity logs', 'Operator'),

  s('features/simulation/presentation/screens/simulation_dashboard_screen.dart', 'SimulationDashboardScreen', 'Simulation', 'Simulation', 'Simulation', '/admin/simulation', 'admin'),
  s('features/simulation/presentation/screens/simulation_fullscreen_screen.dart', 'SimulationFullscreenScreen', 'Simulation', 'Fullscreen simulation', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_scenarios_screen.dart', 'SimulationScenariosScreen', 'Simulation', 'Scenarios', 'Simulation', '/admin/simulation/scenarios', 'admin'),
  s('features/simulation/presentation/screens/simulation_settings_screen.dart', 'SimulationSettingsScreen', 'Simulation', 'Simulation settings', 'Simulation', '/admin/simulation/settings', 'admin'),
  s('features/simulation/presentation/screens/simulation_event_logs_screen.dart', 'SimulationEventLogsScreen', 'Simulation', 'Event logs', 'Simulation', '/admin/simulation/logs', 'admin'),
  s('features/simulation/presentation/screens/simulation_sensor_readings_screen.dart', 'SimulationSensorReadingsScreen', 'Simulation', 'Sensor readings', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_gate_events_screen.dart', 'SimulationGateEventsScreen', 'Simulation', 'Gate events', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_offline_queue_screen.dart', 'SimulationOfflineQueueScreen', 'Simulation', 'Offline queue', 'Simulation', '/admin/simulation/offline-queue', 'admin'),
  s('features/simulation/presentation/screens/simulation_vehicle_entry_screen.dart', 'SimulationVehicleEntryScreen', 'Simulation', 'Vehicle entry', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_vehicle_exit_screen.dart', 'SimulationVehicleExitScreen', 'Simulation', 'Vehicle exit', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_occupancy_screen.dart', 'SimulationOccupancyScreen', 'Simulation', 'Occupancy', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_full_capacity_screen.dart', 'SimulationFullCapacityScreen', 'Simulation', 'Full capacity', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_sensor_failure_screen.dart', 'SimulationSensorFailureScreen', 'Simulation', 'Sensor failure', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_offline_screen.dart', 'SimulationOfflineScreen', 'Simulation', 'Simulator offline', 'Simulation'),
  s('features/simulation/presentation/screens/simulation_reconnection_screen.dart', 'SimulationReconnectionScreen', 'Simulation', 'Reconnection', 'Simulation'),
];

export const requiredDriverScreens = [
  'splash_screen.dart', 'onboarding_screen.dart', 'onboarding_find_parking_screen.dart',
  'onboarding_reservation_screen.dart', 'onboarding_payment_screen.dart', 'login_screen.dart',
  'register_screen.dart', 'forgot_password_screen.dart', 'otp_verification_screen.dart',
  'reset_password_screen.dart', 'authentication_success_screen.dart', 'driver_home_screen.dart',
  'guest_home_screen.dart', 'parking_discovery_screen.dart', 'parking_facility_list_screen.dart',
  'parking_facility_details_screen.dart', 'parking_search_screen.dart', 'parking_filter_sheet.dart',
  'parking_full_screen.dart', 'live_parking_map_screen.dart', 'parking_slot_details_screen.dart',
  'parking_slot_selection_screen.dart', 'parking_slot_unavailable_screen.dart',
  'parking_map_offline_screen.dart', 'my_vehicles_screen.dart', 'add_vehicle_screen.dart',
  'edit_vehicle_screen.dart', 'vehicle_details_screen.dart', 'vehicle_selection_screen.dart',
  'booking_details_screen.dart', 'create_booking_screen.dart', 'review_booking_screen.dart',
  'booking_confirmation_screen.dart', 'booking_success_screen.dart', 'booking_conflict_screen.dart',
  'my_bookings_screen.dart', 'upcoming_bookings_screen.dart', 'active_bookings_screen.dart',
  'past_bookings_screen.dart', 'cancel_booking_sheet.dart', 'booking_expired_screen.dart',
  'qr_ticket_screen.dart', 'ticket_validated_screen.dart', 'ticket_expired_screen.dart',
  'ticket_details_screen.dart', 'parking_guidance_screen.dart', 'arrival_instructions_screen.dart',
  'active_session_screen.dart', 'session_details_screen.dart', 'extend_parking_screen.dart',
  'overstay_warning_screen.dart', 'session_completed_screen.dart', 'exit_authorized_screen.dart',
  'checkout_screen.dart', 'fee_breakdown_screen.dart', 'billing_summary_screen.dart',
  'payment_method_screen.dart', 'payment_confirmation_screen.dart', 'payment_success_screen.dart',
  'payment_failed_screen.dart', 'insufficient_balance_screen.dart', 'wallet_screen.dart',
  'add_demo_funds_screen.dart', 'wallet_transactions_screen.dart',
  'wallet_transaction_details_screen.dart', 'wallet_topup_success_screen.dart',
  'parking_receipt_screen.dart', 'receipt_preview_screen.dart', 'parking_history_screen.dart',
  'history_details_screen.dart', 'parking_prediction_screen.dart', 'prediction_details_screen.dart',
  'notifications_screen.dart', 'notification_details_screen.dart',
  'notification_preferences_screen.dart', 'profile_screen.dart', 'edit_profile_screen.dart',
  'settings_screen.dart', 'appearance_settings_screen.dart', 'change_password_screen.dart',
  'privacy_policy_screen.dart', 'terms_conditions_screen.dart', 'about_screen.dart',
  'help_support_screen.dart', 'faq_screen.dart', 'report_problem_screen.dart',
];

export const requiredAdminScreens = [
  'admin_login_screen.dart', 'admin_dashboard_screen.dart', 'admin_live_parking_screen.dart',
  'admin_system_overview_screen.dart', 'admin_facilities_screen.dart', 'admin_add_facility_screen.dart',
  'admin_edit_facility_screen.dart', 'admin_facility_details_screen.dart', 'admin_floors_screen.dart',
  'admin_add_floor_screen.dart', 'admin_edit_floor_screen.dart', 'admin_zones_screen.dart',
  'admin_add_zone_screen.dart', 'admin_edit_zone_screen.dart', 'admin_parking_slots_screen.dart',
  'admin_add_slot_screen.dart', 'admin_edit_slot_screen.dart', 'admin_slot_details_screen.dart',
  'admin_slot_status_screen.dart', 'admin_layout_editor_screen.dart', 'admin_layout_preview_screen.dart',
  'admin_layout_settings_screen.dart', 'admin_reservations_screen.dart',
  'admin_reservation_details_screen.dart', 'admin_booking_calendar_screen.dart',
  'admin_cancel_reservation_screen.dart', 'admin_parking_sessions_screen.dart',
  'admin_session_details_screen.dart', 'admin_active_sessions_screen.dart',
  'admin_completed_sessions_screen.dart', 'admin_overstay_sessions_screen.dart',
  'admin_gate_control_screen.dart', 'admin_entry_gate_screen.dart', 'admin_exit_gate_screen.dart',
  'admin_gate_logs_screen.dart', 'admin_verify_ticket_screen.dart', 'admin_walk_in_vehicle_screen.dart',
  'admin_exit_validation_screen.dart', 'admin_pricing_rules_screen.dart',
  'admin_create_pricing_rule_screen.dart', 'admin_edit_pricing_rule_screen.dart',
  'admin_pricing_preview_screen.dart', 'admin_transactions_screen.dart',
  'admin_transaction_details_screen.dart', 'admin_refund_screen.dart',
  'admin_payment_summary_screen.dart', 'admin_analytics_screen.dart',
  'admin_occupancy_analytics_screen.dart', 'admin_revenue_analytics_screen.dart',
  'admin_slot_utilization_screen.dart', 'admin_peak_hours_screen.dart', 'admin_reports_screen.dart',
  'admin_report_preview_screen.dart', 'admin_export_history_screen.dart',
  'admin_prediction_dashboard_screen.dart', 'admin_prediction_details_screen.dart',
  'admin_historical_data_screen.dart', 'admin_users_screen.dart', 'admin_user_details_screen.dart',
  'admin_add_user_screen.dart', 'admin_edit_user_screen.dart', 'admin_roles_screen.dart',
  'admin_permissions_screen.dart', 'admin_blocked_users_screen.dart', 'admin_sensor_health_screen.dart',
  'admin_sensor_details_screen.dart', 'admin_sensor_diagnostics_screen.dart',
  'admin_sensor_readings_screen.dart', 'admin_sensor_recalibration_screen.dart',
  'admin_alerts_screen.dart', 'admin_alert_details_screen.dart', 'admin_notifications_screen.dart',
  'admin_settings_screen.dart', 'admin_profile_screen.dart', 'admin_edit_profile_screen.dart',
  'admin_security_settings_screen.dart', 'admin_notification_settings_screen.dart',
  'admin_simulation_settings_screen.dart', 'admin_audit_logs_screen.dart',
];

export const requiredOperatorScreens = [
  'operator_dashboard_screen.dart', 'operator_live_parking_screen.dart',
  'operator_pending_arrivals_screen.dart', 'operator_active_sessions_screen.dart',
  'operator_gate_control_screen.dart', 'operator_verify_ticket_screen.dart',
  'operator_walk_in_registration_screen.dart', 'operator_exit_validation_screen.dart',
  'operator_sensor_alerts_screen.dart', 'operator_simulator_screen.dart',
  'operator_activity_logs_screen.dart', 'operator_profile_screen.dart',
];

export const requiredSimulationScreens = [
  'simulation_dashboard_screen.dart', 'simulation_fullscreen_screen.dart',
  'simulation_scenarios_screen.dart', 'simulation_settings_screen.dart',
  'simulation_event_logs_screen.dart', 'simulation_sensor_readings_screen.dart',
  'simulation_gate_events_screen.dart', 'simulation_offline_queue_screen.dart',
  'simulation_vehicle_entry_screen.dart', 'simulation_vehicle_exit_screen.dart',
  'simulation_occupancy_screen.dart', 'simulation_full_capacity_screen.dart',
  'simulation_sensor_failure_screen.dart', 'simulation_offline_screen.dart',
  'simulation_reconnection_screen.dart',
];

export function assertCatalog() {
  const names = new Set(screens.map((screen) => screen.path.split('/').pop()));
  const missing = [
    ...requiredDriverScreens,
    ...requiredAdminScreens,
    ...requiredOperatorScreens,
    ...requiredSimulationScreens,
  ].filter((name) => !names.has(name));
  if (missing.length > 0) {
    throw new Error(`Missing screens: ${missing.join(', ')}`);
  }
  const routes = screens.map((screen) => screen.route).filter(Boolean);
  const duplicateRoutes = routes.filter((route, index) => routes.indexOf(route) !== index);
  if (duplicateRoutes.length > 0) {
    throw new Error(`Duplicate routes: ${duplicateRoutes.join(', ')}`);
  }
  const classes = screens.map((screen) => screen.className);
  const duplicateClasses = classes.filter((name, index) => classes.indexOf(name) !== index);
  if (duplicateClasses.length > 0) {
    throw new Error(`Duplicate classes: ${duplicateClasses.join(', ')}`);
  }
}

export function routeConstant(className) {
  const base = className.endsWith('Screen') ? className.slice(0, -6) : className;
  return base.charAt(0).toLowerCase() + base.slice(1);
}

export function paramsOf(route) {
  return [...route.matchAll(/:([A-Za-z0-9_]+)/g)].map((match) => match[1]);
}

export function demoLocation(route) {
  return route.replace(/:([A-Za-z0-9_]+)/g, (_, name) => {
    if (!demoIds[name]) {
      throw new Error(`No demo id for :${name}`);
    }
    return demoIds[name];
  });
}
