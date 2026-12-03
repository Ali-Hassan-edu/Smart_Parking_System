import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_local_datasource.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/data/repositories/booking_repository_impl.dart';
import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';
import 'package:smartpark/features/bookings/presentation/states/booking_state.dart';
import 'package:smartpark/features/bookings/domain/usecases/create_booking.dart';
import 'package:smartpark/features/bookings/domain/usecases/get_bookings.dart';
import 'package:smartpark/features/bookings/domain/usecases/get_booking_details.dart';
import 'package:smartpark/features/bookings/domain/usecases/check_booking_availability.dart';
import 'package:smartpark/features/bookings/domain/usecases/cancel_booking.dart';
import 'package:smartpark/features/bookings/domain/usecases/extend_booking.dart';

final createBookingProvider = Provider<CreateBooking>((ref) {
  return CreateBooking(ref.watch(bookingRepositoryProvider));
});

final getBookingsProvider = Provider<GetBookings>((ref) {
  return GetBookings(ref.watch(bookingRepositoryProvider));
});

final getBookingDetailsProvider = Provider<GetBookingDetails>((ref) {
  return GetBookingDetails(ref.watch(bookingRepositoryProvider));
});

final checkBookingAvailabilityProvider = Provider<CheckBookingAvailability>((
  ref,
) {
  return CheckBookingAvailability(ref.watch(bookingRepositoryProvider));
});

final quoteBookingProvider = Provider<BookingRemoteDataSource>((ref) {
  return const BookingRemoteDataSource();
});

final cancelBookingProvider = Provider<CancelBooking>((ref) {
  return CancelBooking(ref.watch(bookingRepositoryProvider));
});

final extendBookingProvider = Provider<ExtendBooking>((ref) {
  return ExtendBooking(ref.watch(bookingRepositoryProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepositoryImpl(
    remote: const BookingRemoteDataSource(),
    local: const BookingLocalDataSource(),
  );
});

class BookingController extends Notifier<BookingState> {
  @override
  BookingState build() => const BookingState.initial();

  void markUnavailable() {
    state = const BookingState(
      errorMessage: 'bookings is not implemented in Phase 1.',
    );
  }
}

final myBookingsProvider = FutureProvider<List<Booking>>((ref) async {
  final auth = ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  if (!auth.signedIn) {
    return [];
  }
  return ref.watch(getBookingsProvider).call();
});

final bookingControllerProvider =
    NotifierProvider<BookingController, BookingState>(BookingController.new);
