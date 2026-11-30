import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class GetBookingDetails {
  const GetBookingDetails(this.repository);

  final BookingRepository repository;

  Future<Booking> call(String bookingId) {
    throw UnimplementedError(
      'GetBookingDetails.call is not implemented in Phase 1.',
    );
  }
}
