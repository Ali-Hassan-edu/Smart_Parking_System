import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/tickets/data/models/parking_ticket_model.dart';

class ParkingTicketRemoteDataSource {
  const ParkingTicketRemoteDataSource(this.client);

  final ApiClient client;

  Future<ParkingTicketModel> fetchForBooking(String bookingId) async {
    final data = await client.requestData(
      'GET',
      '/api/tickets/booking/$bookingId',
    );
    return ParkingTicketModel.fromApi(Map<String, dynamic>.from(data as Map));
  }
}
