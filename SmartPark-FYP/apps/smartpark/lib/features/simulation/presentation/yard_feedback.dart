import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';

enum YardTransitionFailure {
  unavailable,
  sensor,
  access,
  changedSession,
  unconfirmed;

  static YardTransitionFailure fromError(Object error) {
    final code = error is ApiException ? error.code : null;
    return switch (code) {
      // The API cannot resolve the yard confirmation RPC in this deployment.
      'PGRST202' || 'SUPABASE_NOT_CONFIGURED' => unavailable,
      'YARD_SENSOR_UNAVAILABLE' || 'UNKNOWN_SENSOR' => sensor,
      'FORBIDDEN' || 'UNAUTHENTICATED' => access,
      'INVALID_PHASE' || 'SESSION_NOT_FOUND' => changedSession,
      _ => unconfirmed,
    };
  }

  String get nextStep => switch (this) {
    unavailable => 'Retry once the service is available.',
    sensor => 'Check the bay sensor before retrying.',
    access => 'Check your staff sign-in and facility access before retrying.',
    changedSession => 'Refresh the yard queue to check the latest visit status.',
    unconfirmed => 'Check the connection and retry.',
  };
}

/// Shows mapped business errors but never exposes an unrecognized API message.
String yardActionMessage(Object error, String fallback) {
  final code = error is ApiException ? error.code : null;
  if (code == null) return fallback;
  final message = SupabaseGateway.messageFor(code);
  return message == code ? fallback : message;
}
