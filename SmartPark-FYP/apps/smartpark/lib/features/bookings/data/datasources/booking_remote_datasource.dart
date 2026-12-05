import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/bookings/data/models/booking_model.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';

class BookingRemoteDataSource {
  const BookingRemoteDataSource({this.storage = const SecureStorageService()});

  final SecureStorageService storage;

  static String ticketKey(String bookingId) => 'smartpark.ticket.$bookingId';

  Future<List<BookingModel>> fetchAll() {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final rows = await client
          .from('bookings')
          .select()
          .order('scheduled_arrival_at');
      return [for (final row in rows) _model(row)];
    });
  }

  Future<BookingModel> fetchOne(String bookingId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final row = await client
          .from('bookings')
          .select()
          .eq('id', bookingId)
          .single();
      return _model(row);
    });
  }

  Future<BookingModel> create(BookingRequest request) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final result = await client.rpc(
        'create_booking',
        params: {
          'p_slot_id': request.slotId,
          'p_vehicle_id': request.vehicleId,
          'p_arrival': request.scheduledStart.toUtc().toIso8601String(),
          'p_departure': request.scheduledEnd.toUtc().toIso8601String(),
        },
      );
      final body = Map<String, dynamic>.from(result as Map);
      final bookingId = '${body['bookingId']}';
      final token = body['ticketToken']?.toString();
      if (token != null && token.isNotEmpty) {
        await storage.write(ticketKey(bookingId), token);
      }
      return fetchOne(bookingId);
    });
  }

  Future<BookingModel> allocate({
    required String facilityId,
    required String vehicleId,
    required DateTime start,
    required DateTime end,
  }) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final result = await client.rpc(
        'allocate_booking',
        params: {
          'p_facility_id': facilityId,
          'p_vehicle_id': vehicleId,
          'p_arrival': start.toUtc().toIso8601String(),
          'p_departure': end.toUtc().toIso8601String(),
        },
      );
      final body = Map<String, dynamic>.from(result as Map);
      final bookingId = '${body['bookingId']}';
      final token = body['ticketToken']?.toString();
      if (token != null && token.isNotEmpty) {
        await storage.write(ticketKey(bookingId), token);
      }
      return fetchOne(bookingId);
    });
  }

  Future<List<String>> reserveBays({
    required String facilityId,
    required List<String> vehicleIds,
    required DateTime start,
    required DateTime end,
    String? preferredSlotId,
  }) {
    return SupabaseGateway.guard(() async {
      final result = await SupabaseGateway.requireClient().rpc(
        'reserve_multiple_bays',
        params: {
          'p_facility_id': facilityId,
          'p_vehicle_ids': vehicleIds,
          'p_arrival': start.toUtc().toIso8601String(),
          'p_departure': end.toUtc().toIso8601String(),
          'p_preferred_slot_id': preferredSlotId,
        },
      );
      final bookings = (result as List).cast<Map<String, dynamic>>();
      final ids = <String>[];
      for (final booking in bookings) {
        final id = booking['bookingId'] as String;
        ids.add(id);
        final token = booking['ticketToken'] as String?;
        if (token != null && token.isNotEmpty) {
          try {
            await storage.write(ticketKey(id), token);
          } on Exception {
            // The reservation is already committed. The pass screen can
            // reissue an unused pass when this device has no cached token.
          }
        }
      }
      if (ids.length != vehicleIds.length) {
        throw const FormatException('Unexpected number of reservations.');
      }
      return ids;
    });
  }

  Future<bool> availability({
    required String slotId,
    required DateTime start,
    required DateTime end,
  }) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final result = await client.rpc(
        'slot_window_available',
        params: {
          'p_slot_id': slotId,
          'p_arrival': start.toUtc().toIso8601String(),
          'p_departure': end.toUtc().toIso8601String(),
        },
      );
      return result == true;
    });
  }

  Future<int> quote({
    required String slotId,
    required String vehicleId,
    required DateTime start,
    required DateTime end,
  }) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final result = await client.rpc(
        'quote_booking',
        params: {
          'p_slot_id': slotId,
          'p_vehicle_id': vehicleId,
          'p_arrival': start.toUtc().toIso8601String(),
          'p_departure': end.toUtc().toIso8601String(),
        },
      );
      if (result is int) {
        return result;
      }
      if (result is num) {
        return result.toInt();
      }
      throw const FormatException('quote_booking did not return an amount.');
    });
  }

  Future<void> cancel(String bookingId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      await client.rpc('cancel_booking', params: {'p_booking_id': bookingId});
    });
  }

  BookingModel _model(Map<String, dynamic> row) {
    return BookingModel.fromApi({
      'id': row['id'],
      'userId': row['user_id'],
      'vehicleId': row['vehicle_id'],
      'facilityId': row['facility_id'],
      'slotId': row['slot_id'],
      'status': row['status'],
      'scheduledArrivalAt': row['scheduled_arrival_at'],
      'scheduledDepartureAt': row['scheduled_departure_at'],
      'createdAt': row['created_at'],
      'updatedAt': row['updated_at'],
    });
  }
}
