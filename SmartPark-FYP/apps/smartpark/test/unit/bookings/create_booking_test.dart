import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_local_datasource.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/data/repositories/booking_repository_impl.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/domain/usecases/create_booking.dart';

void main() {
  test('create booking does not invent a success without Supabase', () async {
    final useCase = CreateBooking(
      BookingRepositoryImpl(
        remote: const BookingRemoteDataSource(),
        local: const BookingLocalDataSource(),
      ),
    );
    await expectLater(
      useCase.call(
        BookingRequest(
          facilityId: 'demo-facility',
          slotId: 'demo-slot',
          vehicleId: 'demo-vehicle',
          scheduledStart: DateTime.utc(2026, 1, 1, 9),
          scheduledEnd: DateTime.utc(2026, 1, 1, 10),
        ),
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.code,
          'code',
          'SUPABASE_NOT_CONFIGURED',
        ),
      ),
    );
  });
}
