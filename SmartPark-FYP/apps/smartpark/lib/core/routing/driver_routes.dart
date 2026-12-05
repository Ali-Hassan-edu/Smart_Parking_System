import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_names.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/features/billing/presentation/screens/checkout_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/booking_details_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/create_booking_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/my_bookings_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/review_booking_screen.dart';
import 'package:smartpark/features/driver_dashboard/presentation/screens/driver_home_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_discovery_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_facility_details_screen.dart';
import 'package:smartpark/features/facilities/presentation/screens/parking_facility_list_screen.dart';
import 'package:smartpark/features/guidance/presentation/screens/parking_guidance_screen.dart';
import 'package:smartpark/features/history/presentation/screens/parking_history_screen.dart';
import 'package:smartpark/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/live_parking_map_screen.dart';
import 'package:smartpark/features/parking/presentation/screens/parking_slot_details_screen.dart';
import 'package:smartpark/features/payments/presentation/screens/payment_method_screen.dart';
import 'package:smartpark/features/prediction/presentation/screens/parking_prediction_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:smartpark/features/profile/presentation/screens/profile_screen.dart';
import 'package:smartpark/features/receipts/presentation/screens/parking_receipt_screen.dart';
import 'package:smartpark/features/sessions/presentation/screens/active_session_screen.dart';
import 'package:smartpark/features/settings/presentation/screens/settings_screen.dart';
import 'package:smartpark/features/support/presentation/screens/help_support_screen.dart';
import 'package:smartpark/features/tickets/presentation/screens/qr_ticket_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/add_vehicle_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/edit_vehicle_screen.dart';
import 'package:smartpark/features/vehicles/presentation/screens/my_vehicles_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/add_demo_funds_screen.dart';
import 'package:smartpark/features/wallet/presentation/screens/wallet_screen.dart';

final driverRoutes = <RouteBase>[
  GoRoute(
    path: RoutePaths.createBooking,
    name: RouteNames.createBooking,
    builder: (context, state) => const CreateBookingScreen(),
  ),
  GoRoute(
    path: RoutePaths.reviewBooking,
    name: RouteNames.reviewBooking,
    builder: (context, state) => ReviewBookingScreen(
      bookingIds: state.uri.queryParametersAll['bookingId'] ?? const [],
    ),
  ),
  GoRoute(
    path: RoutePaths.addDemoFunds,
    name: RouteNames.addDemoFunds,
    builder: (context, state) => const AddDemoFundsScreen(),
  ),
  GoRoute(
    path: RoutePaths.notifications,
    name: RouteNames.notifications,
    builder: (context, state) => const NotificationsScreen(),
  ),
  GoRoute(
    path: RoutePaths.addVehicle,
    name: RouteNames.addVehicle,
    builder: (context, state) => const AddVehicleScreen(),
  ),
  GoRoute(
    path: RoutePaths.parkingFacilityList,
    name: RouteNames.parkingFacilityList,
    builder: (context, state) => const ParkingFacilityListScreen(),
  ),
  GoRoute(
    path: RoutePaths.parkingPrediction,
    name: RouteNames.parkingPrediction,
    builder: (context, state) => const ParkingPredictionScreen(),
  ),
  GoRoute(
    path: RoutePaths.myVehicles,
    name: RouteNames.myVehicles,
    builder: (context, state) => const MyVehiclesScreen(),
  ),
  GoRoute(
    path: RoutePaths.myBookings,
    name: RouteNames.myBookings,
    builder: (context, state) => const MyBookingsScreen(),
  ),
  GoRoute(
    path: RoutePaths.settings,
    name: RouteNames.settings,
    builder: (context, state) => const SettingsScreen(),
  ),
  GoRoute(
    path: RoutePaths.parkingDiscovery,
    name: RouteNames.parkingDiscovery,
    builder: (context, state) => const ParkingDiscoveryScreen(),
  ),
  GoRoute(
    path: RoutePaths.parkingHistory,
    name: RouteNames.parkingHistory,
    builder: (context, state) => const ParkingHistoryScreen(),
  ),
  GoRoute(
    path: RoutePaths.editProfile,
    builder: (context, state) => const EditProfileScreen(),
  ),
  GoRoute(
    path: RoutePaths.profile,
    name: RouteNames.profile,
    builder: (context, state) => const ProfileScreen(),
  ),
  GoRoute(
    path: RoutePaths.helpSupport,
    name: RouteNames.helpSupport,
    builder: (context, state) => const HelpSupportScreen(),
  ),
  GoRoute(
    path: RoutePaths.wallet,
    name: RouteNames.wallet,
    builder: (context, state) => const WalletScreen(),
  ),
  GoRoute(
    path: RoutePaths.driverHome,
    name: RouteNames.driverHome,
    builder: (context, state) => const DriverHomeScreen(),
  ),
  GoRoute(
    path: RoutePaths.editVehicle,
    name: RouteNames.editVehicle,
    builder: (context, state) =>
        EditVehicleScreen(vehicleId: state.pathParameters['vehicleId']),
  ),
  GoRoute(
    path: RoutePaths.liveParkingMap,
    name: RouteNames.liveParkingMap,
    builder: (context, state) =>
        LiveParkingMapScreen(facilityId: state.pathParameters['facilityId']),
  ),
  GoRoute(
    path: RoutePaths.parkingFacilityDetails,
    name: RouteNames.parkingFacilityDetails,
    builder: (context, state) => ParkingFacilityDetailsScreen(
      facilityId: state.pathParameters['facilityId'],
    ),
  ),
  GoRoute(
    path: RoutePaths.bookingDetails,
    name: RouteNames.bookingDetails,
    builder: (context, state) =>
        BookingDetailsScreen(bookingId: state.pathParameters['bookingId']),
  ),
  GoRoute(
    path: RoutePaths.parkingGuidance,
    name: RouteNames.parkingGuidance,
    builder: (context, state) =>
        ParkingGuidanceScreen(bookingId: state.pathParameters['bookingId']),
  ),
  GoRoute(
    path: RoutePaths.activeSession,
    name: RouteNames.activeSession,
    builder: (context, state) =>
        ActiveSessionScreen(sessionId: state.pathParameters['sessionId']),
  ),
  GoRoute(
    path: RoutePaths.checkout,
    name: RouteNames.checkout,
    builder: (context, state) =>
        CheckoutScreen(sessionId: state.pathParameters['sessionId']),
  ),
  GoRoute(
    path: RoutePaths.parkingReceipt,
    name: RouteNames.parkingReceipt,
    builder: (context, state) =>
        ParkingReceiptScreen(receiptId: state.pathParameters['receiptId']),
  ),
  GoRoute(
    path: RoutePaths.qrTicket,
    name: RouteNames.qrTicket,
    builder: (context, state) =>
        QrTicketScreen(bookingId: state.pathParameters['bookingId']),
  ),
  GoRoute(
    path: RoutePaths.paymentMethod,
    name: RouteNames.paymentMethod,
    builder: (context, state) =>
        PaymentMethodScreen(sessionId: state.pathParameters['sessionId']),
  ),
  GoRoute(
    path: RoutePaths.parkingSlotDetails,
    name: RouteNames.parkingSlotDetails,
    builder: (context, state) =>
        ParkingSlotDetailsScreen(slotId: state.pathParameters['slotId']),
  ),
];
