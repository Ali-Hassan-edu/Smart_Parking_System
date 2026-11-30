import 'package:smartpark/features/bookings/data/models/booking_model.dart';

class BookingLocalDataSource {
  const BookingLocalDataSource();

  Future<void> cache(List<BookingModel> items) {
    throw UnimplementedError(
      'BookingLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}
