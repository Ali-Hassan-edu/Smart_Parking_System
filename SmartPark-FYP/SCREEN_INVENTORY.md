# Screen inventory

Generated from `scripts/scaffold/catalog.mjs`. Counts: 192 screen files, 86 driver, 79 administrator, 12 operator, 15 simulator. 82 of those files have a GoRouter path. Sheets and alternate states share a parent route.

The generated table below is historical. Administrator facility, floor, zone, bay, layout, pricing, user, reservation, session, sensor, alert, and settings screens, and the operator arrival, walk-in, ticket, exit, session, alert, and log screens, now perform their listed operations instead of rendering `PlaceholderScreen`. Other unlisted routes can still be placeholders. The screen gallery is compiled only when `dart.vm.product` is false.

## Authentication

| Class | File | Route |
| --- | --- | --- |
| SplashScreen | features/splash/presentation/screens/splash_screen.dart | /splash |
| OnboardingScreen | features/onboarding/presentation/screens/onboarding_screen.dart | /onboarding |
| OnboardingFindParkingScreen | features/onboarding/presentation/screens/onboarding_find_parking_screen.dart | — |
| OnboardingReservationScreen | features/onboarding/presentation/screens/onboarding_reservation_screen.dart | — |
| OnboardingPaymentScreen | features/onboarding/presentation/screens/onboarding_payment_screen.dart | — |
| LoginScreen | features/authentication/presentation/screens/login_screen.dart | /login |
| RegisterScreen | features/authentication/presentation/screens/register_screen.dart | /register |
| ForgotPasswordScreen | features/authentication/presentation/screens/forgot_password_screen.dart | /forgot-password |
| OtpVerificationScreen | features/authentication/presentation/screens/otp_verification_screen.dart | /verify-otp |
| ResetPasswordScreen | features/authentication/presentation/screens/reset_password_screen.dart | /reset-password |

## Dialogs and alternative states

| Class | File | Route |
| --- | --- | --- |
| AuthenticationSuccessScreen | features/authentication/presentation/screens/authentication_success_screen.dart | — |
| ParkingFilterSheet | features/facilities/presentation/screens/parking_filter_sheet.dart | — |
| ParkingFullScreen | features/facilities/presentation/screens/parking_full_screen.dart | — |
| ParkingSlotUnavailableScreen | features/parking/presentation/screens/parking_slot_unavailable_screen.dart | — |
| ParkingMapOfflineScreen | features/parking/presentation/screens/parking_map_offline_screen.dart | — |
| BookingSuccessScreen | features/bookings/presentation/screens/booking_success_screen.dart | — |
| BookingConflictScreen | features/bookings/presentation/screens/booking_conflict_screen.dart | — |
| CancelBookingSheet | features/bookings/presentation/screens/cancel_booking_sheet.dart | — |
| BookingExpiredScreen | features/bookings/presentation/screens/booking_expired_screen.dart | — |
| AdminCancelReservationScreen | features/bookings/presentation/screens/admin_cancel_reservation_screen.dart | — |
| TicketValidatedScreen | features/tickets/presentation/screens/ticket_validated_screen.dart | — |
| TicketExpiredScreen | features/tickets/presentation/screens/ticket_expired_screen.dart | — |
| OverstayWarningScreen | features/sessions/presentation/screens/overstay_warning_screen.dart | — |
| SessionCompletedScreen | features/sessions/presentation/screens/session_completed_screen.dart | — |
| ExitAuthorizedScreen | features/sessions/presentation/screens/exit_authorized_screen.dart | — |
| PaymentSuccessScreen | features/payments/presentation/screens/payment_success_screen.dart | — |
| PaymentFailedScreen | features/payments/presentation/screens/payment_failed_screen.dart | — |
| InsufficientBalanceScreen | features/payments/presentation/screens/insufficient_balance_screen.dart | — |
| WalletTopupSuccessScreen | features/wallet/presentation/screens/wallet_topup_success_screen.dart | — |

## Administrator

| Class | File | Route |
| --- | --- | --- |
| AdminLoginScreen | features/authentication/presentation/screens/admin_login_screen.dart | /admin/login |
| AdminFacilitiesScreen | features/facilities/presentation/screens/admin_facilities_screen.dart | /admin/facilities |
| AdminAddFacilityScreen | features/facilities/presentation/screens/admin_add_facility_screen.dart | /admin/facilities/add |
| AdminEditFacilityScreen | features/facilities/presentation/screens/admin_edit_facility_screen.dart | — |
| AdminFacilityDetailsScreen | features/facilities/presentation/screens/admin_facility_details_screen.dart | /admin/facilities/:facilityId |
| AdminFloorsScreen | features/floors/presentation/screens/admin_floors_screen.dart | /admin/floors |
| AdminAddFloorScreen | features/floors/presentation/screens/admin_add_floor_screen.dart | — |
| AdminEditFloorScreen | features/floors/presentation/screens/admin_edit_floor_screen.dart | — |
| AdminZonesScreen | features/zones/presentation/screens/admin_zones_screen.dart | /admin/zones |
| AdminAddZoneScreen | features/zones/presentation/screens/admin_add_zone_screen.dart | — |
| AdminEditZoneScreen | features/zones/presentation/screens/admin_edit_zone_screen.dart | — |
| AdminParkingSlotsScreen | features/parking/presentation/screens/admin_parking_slots_screen.dart | /admin/slots |
| AdminAddSlotScreen | features/parking/presentation/screens/admin_add_slot_screen.dart | /admin/slots/add |
| AdminEditSlotScreen | features/parking/presentation/screens/admin_edit_slot_screen.dart | — |
| AdminSlotDetailsScreen | features/parking/presentation/screens/admin_slot_details_screen.dart | /admin/slots/:slotId |
| AdminSlotStatusScreen | features/parking/presentation/screens/admin_slot_status_screen.dart | — |
| AdminLayoutEditorScreen | features/layout_editor/presentation/screens/admin_layout_editor_screen.dart | /admin/layout-editor |
| AdminLayoutPreviewScreen | features/layout_editor/presentation/screens/admin_layout_preview_screen.dart | — |
| AdminLayoutSettingsScreen | features/layout_editor/presentation/screens/admin_layout_settings_screen.dart | — |
| AdminReservationsScreen | features/bookings/presentation/screens/admin_reservations_screen.dart | /admin/reservations |
| AdminReservationDetailsScreen | features/bookings/presentation/screens/admin_reservation_details_screen.dart | /admin/reservations/:bookingId |
| AdminBookingCalendarScreen | features/bookings/presentation/screens/admin_booking_calendar_screen.dart | — |
| AdminParkingSessionsScreen | features/sessions/presentation/screens/admin_parking_sessions_screen.dart | /admin/sessions |
| AdminSessionDetailsScreen | features/sessions/presentation/screens/admin_session_details_screen.dart | /admin/sessions/:sessionId |
| AdminActiveSessionsScreen | features/sessions/presentation/screens/admin_active_sessions_screen.dart | — |
| AdminCompletedSessionsScreen | features/sessions/presentation/screens/admin_completed_sessions_screen.dart | — |
| AdminOverstaySessionsScreen | features/sessions/presentation/screens/admin_overstay_sessions_screen.dart | — |
| AdminGateControlScreen | features/gate_control/presentation/screens/admin_gate_control_screen.dart | /admin/gates |
| AdminGateLogsScreen | features/gate_control/presentation/screens/admin_gate_logs_screen.dart | /admin/gates/logs |
| AdminEntryGateScreen | features/gate_control/presentation/screens/admin_entry_gate_screen.dart | — |
| AdminExitGateScreen | features/gate_control/presentation/screens/admin_exit_gate_screen.dart | — |
| AdminVerifyTicketScreen | features/gate_control/presentation/screens/admin_verify_ticket_screen.dart | — |
| AdminWalkInVehicleScreen | features/gate_control/presentation/screens/admin_walk_in_vehicle_screen.dart | — |
| AdminExitValidationScreen | features/gate_control/presentation/screens/admin_exit_validation_screen.dart | — |
| AdminPricingRulesScreen | features/billing/presentation/screens/admin_pricing_rules_screen.dart | /admin/pricing |
| AdminCreatePricingRuleScreen | features/billing/presentation/screens/admin_create_pricing_rule_screen.dart | /admin/pricing/add |
| AdminEditPricingRuleScreen | features/billing/presentation/screens/admin_edit_pricing_rule_screen.dart | — |
| AdminPricingPreviewScreen | features/billing/presentation/screens/admin_pricing_preview_screen.dart | — |
| AdminTransactionsScreen | features/payments/presentation/screens/admin_transactions_screen.dart | /admin/transactions |
| AdminTransactionDetailsScreen | features/payments/presentation/screens/admin_transaction_details_screen.dart | — |
| AdminRefundScreen | features/payments/presentation/screens/admin_refund_screen.dart | — |
| AdminPaymentSummaryScreen | features/payments/presentation/screens/admin_payment_summary_screen.dart | — |
| AdminNotificationsScreen | features/notifications/presentation/screens/admin_notifications_screen.dart | — |
| AdminAuditLogsScreen | features/settings/presentation/screens/admin_audit_logs_screen.dart | /admin/audit-logs |
| AdminDashboardScreen | features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart | /admin/dashboard |
| AdminLiveParkingScreen | features/admin_dashboard/presentation/screens/admin_live_parking_screen.dart | /admin/live-parking |
| AdminSystemOverviewScreen | features/admin_dashboard/presentation/screens/admin_system_overview_screen.dart | — |
| AdminUsersScreen | features/users/presentation/screens/admin_users_screen.dart | /admin/users |
| AdminUserDetailsScreen | features/users/presentation/screens/admin_user_details_screen.dart | — |
| AdminAddUserScreen | features/users/presentation/screens/admin_add_user_screen.dart | — |
| AdminEditUserScreen | features/users/presentation/screens/admin_edit_user_screen.dart | — |
| AdminBlockedUsersScreen | features/users/presentation/screens/admin_blocked_users_screen.dart | — |
| AdminRolesScreen | features/roles/presentation/screens/admin_roles_screen.dart | /admin/roles |
| AdminPermissionsScreen | features/roles/presentation/screens/admin_permissions_screen.dart | — |
| AdminAlertsScreen | features/alerts/presentation/screens/admin_alerts_screen.dart | /admin/alerts |
| AdminAlertDetailsScreen | features/alerts/presentation/screens/admin_alert_details_screen.dart | /admin/alerts/:alertId |

## Driver

| Class | File | Route |
| --- | --- | --- |
| DriverHomeScreen | features/driver_dashboard/presentation/screens/driver_home_screen.dart | /driver/home |
| GuestHomeScreen | features/driver_dashboard/presentation/screens/guest_home_screen.dart | — |
| MyVehiclesScreen | features/vehicles/presentation/screens/my_vehicles_screen.dart | /driver/vehicles |
| AddVehicleScreen | features/vehicles/presentation/screens/add_vehicle_screen.dart | /driver/vehicles/add |
| EditVehicleScreen | features/vehicles/presentation/screens/edit_vehicle_screen.dart | /driver/vehicles/:vehicleId/edit |
| VehicleDetailsScreen | features/vehicles/presentation/screens/vehicle_details_screen.dart | — |
| VehicleSelectionScreen | features/vehicles/presentation/screens/vehicle_selection_screen.dart | — |
| ParkingHistoryScreen | features/history/presentation/screens/parking_history_screen.dart | /driver/history |
| HistoryDetailsScreen | features/history/presentation/screens/history_details_screen.dart | — |
| NotificationsScreen | features/notifications/presentation/screens/notifications_screen.dart | /driver/notifications |
| NotificationDetailsScreen | features/notifications/presentation/screens/notification_details_screen.dart | — |
| HelpSupportScreen | features/support/presentation/screens/help_support_screen.dart | /driver/support |
| FaqScreen | features/support/presentation/screens/faq_screen.dart | — |
| ReportProblemScreen | features/support/presentation/screens/report_problem_screen.dart | — |

## Parking

| Class | File | Route |
| --- | --- | --- |
| ParkingDiscoveryScreen | features/facilities/presentation/screens/parking_discovery_screen.dart | /driver/parking |
| ParkingFacilityListScreen | features/facilities/presentation/screens/parking_facility_list_screen.dart | /driver/facilities |
| ParkingFacilityDetailsScreen | features/facilities/presentation/screens/parking_facility_details_screen.dart | /driver/facilities/:facilityId |
| ParkingSearchScreen | features/facilities/presentation/screens/parking_search_screen.dart | — |
| LiveParkingMapScreen | features/parking/presentation/screens/live_parking_map_screen.dart | /driver/parking-map/:facilityId |
| ParkingSlotDetailsScreen | features/parking/presentation/screens/parking_slot_details_screen.dart | /driver/slots/:slotId |
| ParkingSlotSelectionScreen | features/parking/presentation/screens/parking_slot_selection_screen.dart | — |
| ParkingGuidanceScreen | features/guidance/presentation/screens/parking_guidance_screen.dart | /driver/guidance/:bookingId |
| ArrivalInstructionsScreen | features/guidance/presentation/screens/arrival_instructions_screen.dart | — |
| ParkingPredictionScreen | features/prediction/presentation/screens/parking_prediction_screen.dart | /driver/prediction |
| PredictionDetailsScreen | features/prediction/presentation/screens/prediction_details_screen.dart | — |

## Bookings

| Class | File | Route |
| --- | --- | --- |
| MyBookingsScreen | features/bookings/presentation/screens/my_bookings_screen.dart | /driver/bookings |
| CreateBookingScreen | features/bookings/presentation/screens/create_booking_screen.dart | /driver/bookings/create |
| ReviewBookingScreen | features/bookings/presentation/screens/review_booking_screen.dart | /driver/bookings/review |
| BookingDetailsScreen | features/bookings/presentation/screens/booking_details_screen.dart | /driver/bookings/:bookingId |
| BookingConfirmationScreen | features/bookings/presentation/screens/booking_confirmation_screen.dart | — |
| UpcomingBookingsScreen | features/bookings/presentation/screens/upcoming_bookings_screen.dart | — |
| ActiveBookingsScreen | features/bookings/presentation/screens/active_bookings_screen.dart | — |
| PastBookingsScreen | features/bookings/presentation/screens/past_bookings_screen.dart | — |
| QrTicketScreen | features/tickets/presentation/screens/qr_ticket_screen.dart | /driver/tickets/:bookingId |
| TicketDetailsScreen | features/tickets/presentation/screens/ticket_details_screen.dart | — |

## Sessions

| Class | File | Route |
| --- | --- | --- |
| ActiveSessionScreen | features/sessions/presentation/screens/active_session_screen.dart | /driver/sessions/:sessionId |
| SessionDetailsScreen | features/sessions/presentation/screens/session_details_screen.dart | — |
| ExtendParkingScreen | features/sessions/presentation/screens/extend_parking_screen.dart | — |

## Operator

| Class | File | Route |
| --- | --- | --- |
| OperatorActiveSessionsScreen | features/sessions/presentation/screens/operator_active_sessions_screen.dart | /operator/sessions |
| OperatorGateControlScreen | features/gate_control/presentation/screens/operator_gate_control_screen.dart | /operator/gates |
| OperatorVerifyTicketScreen | features/gate_control/presentation/screens/operator_verify_ticket_screen.dart | /operator/verify-ticket |
| OperatorWalkInRegistrationScreen | features/gate_control/presentation/screens/operator_walk_in_registration_screen.dart | /operator/walk-in |
| OperatorExitValidationScreen | features/gate_control/presentation/screens/operator_exit_validation_screen.dart | /operator/exit-validation |
| OperatorProfileScreen | features/profile/presentation/screens/operator_profile_screen.dart | /operator/profile |
| OperatorSensorAlertsScreen | features/device_health/presentation/screens/operator_sensor_alerts_screen.dart | /operator/alerts |
| OperatorDashboardScreen | features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart | /operator/dashboard |
| OperatorLiveParkingScreen | features/operator_dashboard/presentation/screens/operator_live_parking_screen.dart | /operator/live-parking |
| OperatorPendingArrivalsScreen | features/operator_dashboard/presentation/screens/operator_pending_arrivals_screen.dart | /operator/arrivals |
| OperatorSimulatorScreen | features/operator_dashboard/presentation/screens/operator_simulator_screen.dart | /operator/simulation |
| OperatorActivityLogsScreen | features/operator_dashboard/presentation/screens/operator_activity_logs_screen.dart | — |

## Payments

| Class | File | Route |
| --- | --- | --- |
| CheckoutScreen | features/billing/presentation/screens/checkout_screen.dart | /driver/checkout/:sessionId |
| FeeBreakdownScreen | features/billing/presentation/screens/fee_breakdown_screen.dart | — |
| BillingSummaryScreen | features/billing/presentation/screens/billing_summary_screen.dart | — |
| PaymentMethodScreen | features/payments/presentation/screens/payment_method_screen.dart | /driver/payment/:sessionId |
| PaymentConfirmationScreen | features/payments/presentation/screens/payment_confirmation_screen.dart | — |
| ParkingReceiptScreen | features/receipts/presentation/screens/parking_receipt_screen.dart | /driver/receipts/:receiptId |
| ReceiptPreviewScreen | features/receipts/presentation/screens/receipt_preview_screen.dart | — |

## Wallet

| Class | File | Route |
| --- | --- | --- |
| WalletScreen | features/wallet/presentation/screens/wallet_screen.dart | /driver/wallet |
| AddDemoFundsScreen | features/wallet/presentation/screens/add_demo_funds_screen.dart | /driver/wallet/top-up |
| WalletTransactionsScreen | features/wallet/presentation/screens/wallet_transactions_screen.dart | — |
| WalletTransactionDetailsScreen | features/wallet/presentation/screens/wallet_transaction_details_screen.dart | — |

## Analytics

| Class | File | Route |
| --- | --- | --- |
| AdminPredictionDashboardScreen | features/prediction/presentation/screens/admin_prediction_dashboard_screen.dart | /admin/prediction |
| AdminPredictionDetailsScreen | features/prediction/presentation/screens/admin_prediction_details_screen.dart | — |
| AdminHistoricalDataScreen | features/prediction/presentation/screens/admin_historical_data_screen.dart | — |
| AdminAnalyticsScreen | features/analytics/presentation/screens/admin_analytics_screen.dart | /admin/analytics |
| AdminOccupancyAnalyticsScreen | features/analytics/presentation/screens/admin_occupancy_analytics_screen.dart | — |
| AdminRevenueAnalyticsScreen | features/analytics/presentation/screens/admin_revenue_analytics_screen.dart | — |
| AdminSlotUtilizationScreen | features/analytics/presentation/screens/admin_slot_utilization_screen.dart | — |
| AdminPeakHoursScreen | features/analytics/presentation/screens/admin_peak_hours_screen.dart | — |
| AdminReportsScreen | features/reports/presentation/screens/admin_reports_screen.dart | /admin/reports |
| AdminReportPreviewScreen | features/reports/presentation/screens/admin_report_preview_screen.dart | — |
| AdminExportHistoryScreen | features/reports/presentation/screens/admin_export_history_screen.dart | — |

## Settings

| Class | File | Route |
| --- | --- | --- |
| NotificationPreferencesScreen | features/notifications/presentation/screens/notification_preferences_screen.dart | — |
| AdminProfileScreen | features/profile/presentation/screens/admin_profile_screen.dart | — |
| AdminEditProfileScreen | features/profile/presentation/screens/admin_edit_profile_screen.dart | — |
| SettingsScreen | features/settings/presentation/screens/settings_screen.dart | /driver/settings |
| AppearanceSettingsScreen | features/settings/presentation/screens/appearance_settings_screen.dart | — |
| ChangePasswordScreen | features/settings/presentation/screens/change_password_screen.dart | — |
| PrivacyPolicyScreen | features/settings/presentation/screens/privacy_policy_screen.dart | — |
| TermsConditionsScreen | features/settings/presentation/screens/terms_conditions_screen.dart | — |
| AboutScreen | features/settings/presentation/screens/about_screen.dart | — |
| AdminSettingsScreen | features/settings/presentation/screens/admin_settings_screen.dart | /admin/settings |
| AdminSecuritySettingsScreen | features/settings/presentation/screens/admin_security_settings_screen.dart | — |
| AdminNotificationSettingsScreen | features/settings/presentation/screens/admin_notification_settings_screen.dart | — |
| AdminSimulationSettingsScreen | features/settings/presentation/screens/admin_simulation_settings_screen.dart | — |

## Profile

| Class | File | Route |
| --- | --- | --- |
| ProfileScreen | features/profile/presentation/screens/profile_screen.dart | /driver/profile |
| EditProfileScreen | features/profile/presentation/screens/edit_profile_screen.dart | — |

## Sensor Health

| Class | File | Route |
| --- | --- | --- |
| AdminSensorHealthScreen | features/device_health/presentation/screens/admin_sensor_health_screen.dart | /admin/sensors |
| AdminSensorDetailsScreen | features/device_health/presentation/screens/admin_sensor_details_screen.dart | /admin/sensors/:sensorId |
| AdminSensorDiagnosticsScreen | features/device_health/presentation/screens/admin_sensor_diagnostics_screen.dart | — |
| AdminSensorReadingsScreen | features/device_health/presentation/screens/admin_sensor_readings_screen.dart | — |
| AdminSensorRecalibrationScreen | features/device_health/presentation/screens/admin_sensor_recalibration_screen.dart | — |

## Simulation

| Class | File | Route |
| --- | --- | --- |
| SimulationDashboardScreen | features/simulation/presentation/screens/simulation_dashboard_screen.dart | /admin/simulation |
| SimulationFullscreenScreen | features/simulation/presentation/screens/simulation_fullscreen_screen.dart | — |
| SimulationScenariosScreen | features/simulation/presentation/screens/simulation_scenarios_screen.dart | /admin/simulation/scenarios |
| SimulationSettingsScreen | features/simulation/presentation/screens/simulation_settings_screen.dart | /admin/simulation/settings |
| SimulationEventLogsScreen | features/simulation/presentation/screens/simulation_event_logs_screen.dart | /admin/simulation/logs |
| SimulationSensorReadingsScreen | features/simulation/presentation/screens/simulation_sensor_readings_screen.dart | — |
| SimulationGateEventsScreen | features/simulation/presentation/screens/simulation_gate_events_screen.dart | — |
| SimulationOfflineQueueScreen | features/simulation/presentation/screens/simulation_offline_queue_screen.dart | /admin/simulation/offline-queue |
| SimulationVehicleEntryScreen | features/simulation/presentation/screens/simulation_vehicle_entry_screen.dart | — |
| SimulationVehicleExitScreen | features/simulation/presentation/screens/simulation_vehicle_exit_screen.dart | — |
| SimulationOccupancyScreen | features/simulation/presentation/screens/simulation_occupancy_screen.dart | — |
| SimulationFullCapacityScreen | features/simulation/presentation/screens/simulation_full_capacity_screen.dart | — |
| SimulationSensorFailureScreen | features/simulation/presentation/screens/simulation_sensor_failure_screen.dart | — |
| SimulationOfflineScreen | features/simulation/presentation/screens/simulation_offline_screen.dart | — |
| SimulationReconnectionScreen | features/simulation/presentation/screens/simulation_reconnection_screen.dart | — |
