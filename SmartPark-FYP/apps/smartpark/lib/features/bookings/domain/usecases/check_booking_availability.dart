import 'package:smartpark/features/bookings/domain/repositories/booking_repository.dart';

class CheckBookingAvailability {
  const CheckBookingAvailability(this.repository);

  final BookingRepository repository;

  Future<bool> call({
    required String slotId,
    required DateTime start,
    required DateTime end,
  }) {
    throw UnimplementedError(
      'CheckBookingAvailability.call is not implemented in Phase 1.',
    );
  }
}
