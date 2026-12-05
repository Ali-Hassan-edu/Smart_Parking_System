import 'package:smartpark/core/supabase/supabase_gateway.dart';

class ParkingLifecycleApi {
  const ParkingLifecycleApi();

  Future<Map<String, dynamic>?> activeSession() {
    return SupabaseGateway.guard(() async {
      final result = await SupabaseGateway.requireClient().rpc(
        'get_active_parking_session',
      );
      if (result == null) {
        return null;
      }
      return Map<String, dynamic>.from(result as Map);
    });
  }

  Future<String?> visitIdForBooking(String bookingId) {
    return SupabaseGateway.guard(() async {
      final client = SupabaseGateway.requireClient();
      final owner = client.auth.currentUser?.id;
      if (owner == null) return null;
      final row = await client
          .from('parking_sessions')
          .select('id')
          .eq('booking_id', bookingId)
          .eq('user_id', owner)
          .maybeSingle();
      return row?['id'] as String?;
    });
  }

  Future<Map<String, dynamic>> quoteCheckout(String sessionId) {
    return _map('quote_checkout', {'p_session_id': sessionId});
  }

  Future<Map<String, dynamic>> pay(String sessionId, String idempotencyKey) {
    return _map('pay_parking_session', {
      'p_session_id': sessionId,
      'p_idempotency_key': idempotencyKey,
    });
  }

  Future<Map<String, dynamic>> confirmParked(String sessionId) {
    return _map('confirm_vehicle_parked', {'p_session_id': sessionId});
  }

  Future<Map<String, dynamic>> commitYardTransition(
    String sessionId, {
    required bool exiting,
  }) {
    return _map('staff_commit_yard_transition', {
      'p_session_id': sessionId,
      'p_transition': exiting ? 'exit' : 'park',
    });
  }

  Future<Map<String, dynamic>> authorizeEntry(String token) {
    return _map('authorize_entry', {'p_token': token.trim()});
  }

  Future<Map<String, dynamic>> decideEntry(String token) {
    return _map('decide_entry', {'p_token': token.trim()});
  }

  Future<Map<String, dynamic>> staffOpenEntry(String bookingId) {
    return _map('staff_open_entry', {'p_booking_id': bookingId});
  }

  Future<Map<String, dynamic>> staffCollectDemoFee(String sessionId) {
    return _map('staff_collect_demo_fee', {'p_session_id': sessionId});
  }

  Future<Map<String, dynamic>> presentOwnTicket(String token) {
    return _map('present_own_ticket', {'p_token': token.trim()});
  }

  Future<Map<String, dynamic>> departAfterPayment(String sessionId) {
    return _map('depart_after_payment', {'p_session_id': sessionId});
  }

  Future<Map<String, dynamic>> authorizeExit(String sessionId) {
    return _map('authorize_exit', {'p_session_id': sessionId});
  }

  Future<Map<String, dynamic>> complete(String sessionId) {
    return _map('complete_parking_session', {'p_session_id': sessionId});
  }

  Future<List<Map<String, dynamic>>> history() {
    return SupabaseGateway.guard(() async {
      final result = await SupabaseGateway.requireClient().rpc(
        'get_parking_history',
      );
      if (result is! List) {
        return [];
      }
      return [for (final row in result) Map<String, dynamic>.from(row as Map)];
    });
  }

  Future<Map<String, dynamic>> receiptForBooking(String bookingId) {
    return _map('get_parking_receipt', {'p_booking_id': bookingId});
  }

  Future<Map<String, dynamic>> _map(String name, Map<String, dynamic> params) {
    return SupabaseGateway.guard(() async {
      final result = await SupabaseGateway.requireClient().rpc(
        name,
        params: params,
      );
      return Map<String, dynamic>.from(result as Map);
    });
  }
}

String minorLabel(Object? minor, {String currency = 'PKR'}) {
  final value = minor is int
      ? minor
      : minor is num
      ? minor.toInt()
      : int.tryParse('$minor') ?? 0;
  return '$currency ${(value / 100).toStringAsFixed(2)}';
}
