import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class CreateBooking {
  const CreateBooking(this.repository);

  final BookingRepository repository;

  Future<Booking> call(BookingRequest request) {
    return repository.createBooking(request);
  }
}
