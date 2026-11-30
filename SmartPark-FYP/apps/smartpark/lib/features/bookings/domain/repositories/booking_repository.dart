import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';

abstract interface class BookingRepository {
  Future<Booking> createBooking(BookingRequest request);
  Future<List<Booking>> getBookings();
  Future<Booking> getBookingDetails(String bookingId);
  Future<bool> checkAvailability({
    required String slotId,
    required DateTime start,
    required DateTime end,
  });
  Future<void> cancelBooking(String bookingId);
  Future<Booking> extendBooking({
    required String bookingId,
    required DateTime newEnd,
  });
}
