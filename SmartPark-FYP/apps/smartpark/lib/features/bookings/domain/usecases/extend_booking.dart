import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class ExtendBooking {
  const ExtendBooking(this.repository);

  final BookingRepository repository;

  Future<Booking> call({required String bookingId, required DateTime newEnd}) {
    throw UnimplementedError(
      'ExtendBooking.call is not implemented in Phase 1.',
    );
  }
}
