import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class CancelBooking {
  const CancelBooking(this.repository);

  final BookingRepository repository;

  Future<void> call(String bookingId) {
    return repository.cancelBooking(bookingId);
  }
}
