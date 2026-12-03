import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/tickets/data/models/parking_ticket_model.dart';

class ParkingTicketRemoteDataSource {
  const ParkingTicketRemoteDataSource({
    this.storage = const SecureStorageService(),
  });

  final SecureStorageService storage;

  Future<ParkingTicketModel> fetchForBooking(String bookingId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final booking = await client
          .from('bookings')
          .select('id, scheduled_arrival_at, hold_deadline')
          .eq('id', bookingId)
          .single();
      var token = await storage.read(
        BookingRemoteDataSource.ticketKey(bookingId),
      );
      if (token == null || token.isEmpty) {
        final reissued = await client.rpc(
          'reissue_ticket',
          params: {'p_booking_id': bookingId},
        );
        token = '$reissued';
        await storage.write(
          BookingRemoteDataSource.ticketKey(bookingId),
          token,
        );
      }
      return ParkingTicketModel.fromApi({
        'bookingId': booking['id'],
        'token': token,
        'arrivalAt': booking['scheduled_arrival_at'],
        'expiresAt': booking['hold_deadline'],
      });
    });
  }
}
