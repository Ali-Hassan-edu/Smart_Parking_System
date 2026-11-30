import 'package:smartpark/features/bookings/data/datasources/booking_local_datasource.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class BookingRepositoryImpl implements BookingRepository {
  const BookingRepositoryImpl({required this.remote, required this.local});

  final BookingRemoteDataSource remote;
  final BookingLocalDataSource local;

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    return (await remote.create(request)).toEntity();
  }

  @override
  Future<List<Booking>> getBookings() async {
    final bookings = await remote.fetchAll();
    return bookings.map((item) => item.toEntity()).toList();
  }

  @override
  Future<Booking> getBookingDetails(String bookingId) async {
    return (await remote.fetchOne(bookingId)).toEntity();
  }

  @override
  Future<bool> checkAvailability({
    required String slotId,
    required DateTime start,
    required DateTime end,
  }) {
    return remote.availability(slotId: slotId, start: start, end: end);
  }

  @override
  Future<void> cancelBooking(String bookingId) {
    return remote.cancel(bookingId);
  }

  @override
  Future<Booking> extendBooking({
    required String bookingId,
    required DateTime newEnd,
  }) {
    throw UnimplementedError(
      'Booking extension is reserved for a later phase.',
    );
  }
}
