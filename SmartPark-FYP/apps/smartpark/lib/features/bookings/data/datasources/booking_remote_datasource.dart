import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/bookings/data/models/booking_model.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';

class BookingRemoteDataSource {
  const BookingRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<BookingModel>> fetchAll() async {
    final data = await client.requestData('GET', '/api/bookings');
    return (data as List)
        .map(
          (item) =>
              BookingModel.fromApi(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<BookingModel> fetchOne(String bookingId) async {
    final data = await client.requestData('GET', '/api/bookings/$bookingId');
    return BookingModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<BookingModel> create(BookingRequest request) async {
    final data = await client.requestData(
      'POST',
      '/api/bookings',
      body: {
        'vehicleId': request.vehicleId,
        'slotId': request.slotId,
        'scheduledArrivalAt': request.scheduledStart.toUtc().toIso8601String(),
        'scheduledDepartureAt': request.scheduledEnd.toUtc().toIso8601String(),
      },
    );
    return BookingModel.fromApi(Map<String, dynamic>.from(data as Map));
  }

  Future<bool> availability({
    required String slotId,
    required DateTime start,
    required DateTime end,
  }) async {
    final data = await client.requestData(
      'POST',
      '/api/bookings/availability',
      body: {
        'slotId': slotId,
        'scheduledArrivalAt': start.toUtc().toIso8601String(),
        'scheduledDepartureAt': end.toUtc().toIso8601String(),
      },
    );
    final body = Map<String, dynamic>.from(data as Map);
    return body['available'] == true;
  }

  Future<void> cancel(String bookingId) async {
    await client.requestData('POST', '/api/bookings/$bookingId/cancel');
  }
}
