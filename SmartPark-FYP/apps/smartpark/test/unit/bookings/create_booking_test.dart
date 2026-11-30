import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_local_datasource.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/data/repositories/booking_repository_impl.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/domain/usecases/create_booking.dart';

void main() {
  test(
    'create booking sends the selected window and does not invent a success',
    () async {
      final dio = Dio();
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            expect(options.path, '/api/bookings');
            expect(options.data['slotId'], 'demo-slot');
            expect(options.data['vehicleId'], 'demo-vehicle');
            expect(options.data['scheduledArrivalAt'], isA<String>());
            handler.reject(
              DioException(
                requestOptions: options,
                response: Response<Object>(
                  requestOptions: options,
                  statusCode: 401,
                  data: {
                    'success': false,
                    'error': {
                      'code': 'UNAUTHENTICATED',
                      'message': 'Authentication is required.',
                    },
                  },
                ),
              ),
            );
          },
        ),
      );
      final useCase = CreateBooking(
        BookingRepositoryImpl(
          remote: BookingRemoteDataSource(ApiClient(dio)),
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
            'UNAUTHENTICATED',
          ),
        ),
      );
    },
  );
}
