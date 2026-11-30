import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class GetBookings {
  const GetBookings(this.repository);

  final BookingRepository repository;

  Future<List<Booking>> call() {
    return repository.getBookings();
  }
}
