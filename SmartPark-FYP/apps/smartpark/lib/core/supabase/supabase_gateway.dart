import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/supabase_bootstrap.dart';

/// Shared access to the configured Supabase client and its error mapping.
abstract final class SupabaseGateway {
  static SupabaseClient? requireClientOrNull() =>
      SupabaseBootstrap.clientOrNull;

  static SupabaseClient requireClient() {
    final client = requireClientOrNull();
    if (client == null) {
      throw ApiException(
        message:
            'Supabase is not configured. Start the app with dart_defines.json.',
        code: 'SUPABASE_NOT_CONFIGURED',
      );
    }
    return client;
  }

  /// Bumped by every call that may change data and by live database changes.
  /// Cached reads (see staffRows) are only reused within one generation.
  static int changeGeneration = 0;

  static void markChanged() => changeGeneration++;

  /// Runs a Supabase call and maps its errors. Pass [read] for calls that only
  /// read, so they do not invalidate cached rows.
  static Future<T> guard<T>(Future<T> Function() action, {bool read = false}) async {
    if (!read) markChanged();
    try {
      return await action();
    } on ApiException {
      rethrow;
    } on AuthException catch (error) {
      throw ApiException(
        message: error.message,
        code: error.code,
        statusCode: int.tryParse(error.statusCode ?? ''),
      );
    } on PostgrestException catch (error) {
      final code = knownCode(error.message);
      throw ApiException(
        message: messageFor(code ?? error.message),
        code: code ?? error.code,
        statusCode: int.tryParse('${error.code}'),
      );
    }
  }

  static String? knownCode(String message) {
    const codes = [
      'UNAUTHENTICATED',
      'FORBIDDEN',
      'BOOKING_CONFLICT',
      'BOOKING_NOT_FOUND',
      'BOOKING_NOT_CANCELLABLE',
      'INVALID_WINDOW',
      'RESERVATION_VEHICLE_NOT_FOUND',
      'SELECT_DISTINCT_VEHICLES',
      'VEHICLE_RESERVATION_CONFLICT',
      'INSUFFICIENT_AVAILABLE_BAYS',
      'PREFERRED_BAY_UNAVAILABLE',
      'VEHICLE_NOT_FOUND',
      'VEHICLE_IN_USE',
      'SLOT_NOT_FOUND',
      'SLOT_UNAVAILABLE',
      'SLOT_OCCUPIED',
      'INCOMPATIBLE_VEHICLE',
      'PRICING_UNAVAILABLE',
      'INVALID_TICKET',
      'TICKET_EXPIRED',
      'TICKET_ALREADY_USED',
      'TICKET_NOT_FOUND',
      'TICKET_NOT_REISSUABLE',
      'DUPLICATE_USE',
      'DUPLICATE_EVENT',
      'UNKNOWN_SENSOR',
      'OUT_OF_ORDER',
      'INVALID_READING',
      'INVALID_ENVELOPE',
      'INVALID_AMOUNT',
      'INSUFFICIENT_FUNDS',
      'CHECKOUT_EXPIRED',
      'ALREADY_PAID',
      'PAYMENT_REQUIRED',
      'INVALID_PHASE',
      'SESSION_NOT_FOUND',
      'SLOT_NOT_EMPTY',
      'WALLET_NOT_FOUND',
      'RECEIPT_NOT_FOUND',
      'ACCOUNT_BLOCKED',
      'EMAIL_NOT_CONFIRMED',
      'FACILITY_DISABLED',
      'FACILITY_IN_USE',
      'SLOT_IN_USE',
      'RULE_IN_USE',
      'INVALID_INPUT',
      'INVALID_ROLE',
      'SELF_ROLE',
      'AMBIGUOUS_PLATE',
      'WALK_IN_HOLDER_MISSING',
      'FIXTURE_CAPACITY',
      'DRIVER_MUST_PAY',
      'REFUND_NOT_ELIGIBLE',
      'PAYMENT_NOT_FOUND',
      'NOT_AT_GATE',
      'TOO_EARLY',
      'SENSOR_CONFIRMS_PARKING',
      'BOOKED_BAY_PROTECTED',
      'YARD_SENSOR_UNAVAILABLE',
      'REQUEST_NOT_FOUND',
      'INVALID_STATE',
    ];
    for (final code in codes) {
      if (message.contains(code)) {
        return code;
      }
    }
    return null;
  }

  static String messageFor(String code) {
    switch (code) {
      case 'BOOKING_CONFLICT':
        return 'That bay is already reserved for the selected time.';
      case 'RESERVATION_VEHICLE_NOT_FOUND':
        return 'A selected vehicle is no longer registered to your account.';
      case 'SELECT_DISTINCT_VEHICLES':
        return 'Select a different registered vehicle for every bay.';
      case 'VEHICLE_RESERVATION_CONFLICT':
        return 'A selected vehicle already has a visit that overlaps this time.';
      case 'INSUFFICIENT_AVAILABLE_BAYS':
        return 'There are not enough compatible bays for this time. Try fewer bays or another time.';
      case 'PREFERRED_BAY_UNAVAILABLE':
        return 'The selected bay is unavailable for this vehicle or time. Choose another bay or let SmartPark assign one.';
      case 'SLOT_OCCUPIED':
        return 'That bay is occupied for the selected arrival.';
      case 'SLOT_UNAVAILABLE':
        return 'That bay is not available for reservation.';
      case 'INCOMPATIBLE_VEHICLE':
        return 'The selected vehicle cannot use this bay.';
      case 'INVALID_WINDOW':
        return 'Choose a departure after arrival, and an arrival that is not in the past.';
      case 'VEHICLE_IN_USE':
        return 'This vehicle has an active reservation and cannot be removed.';
      case 'ACCOUNT_BLOCKED':
        return 'This account is blocked.';
      case 'EMAIL_NOT_CONFIRMED':
        return 'Confirm the email address before signing in.';
      case 'TICKET_NOT_REISSUABLE':
        return 'This ticket can no longer be shown again.';
      case 'TICKET_EXPIRED':
        return 'This reservation can no longer enter. The hold time has passed.';
      case 'TICKET_ALREADY_USED':
        return 'This pass was already used for entry.';
      case 'FIXTURE_CAPACITY':
        return 'The yard does not have enough free bays for the authorization test.';
      case 'FORBIDDEN':
        return 'You do not have permission for this action.';
      case 'UNAUTHENTICATED':
        return 'Sign in to continue.';
      case 'INSUFFICIENT_FUNDS':
        return 'The demo wallet does not have enough funds for this fee.';
      case 'CHECKOUT_EXPIRED':
        return 'The checkout quote expired. Request a new quote.';
      case 'PAYMENT_REQUIRED':
        return 'Exit stays closed until the parking fee is paid.';
      case 'INVALID_PHASE':
        return 'That session is not in the required state.';
      case 'SLOT_NOT_EMPTY':
        return 'The bay is still occupied. Wait for three matching empty readings.';
      case 'ALREADY_PAID':
        return 'This session is already paid.';
      case 'FACILITY_DISABLED':
        return 'This facility is disabled and cannot take a new reservation.';
      case 'FACILITY_IN_USE':
        return 'This facility still has an active reservation.';
      case 'SLOT_IN_USE':
        return 'This bay has an active reservation or session. Identity and availability stay unchanged.';
      case 'RULE_IN_USE':
        return 'This pricing rule is attached to an active reservation. Add a new effective date instead of changing the rate.';
      case 'INVALID_INPUT':
        return 'Check the required fields and try again.';
      case 'INVALID_ROLE':
        return 'Choose driver, operator, or administrator. Facility access is only for operators.';
      case 'SELF_ROLE':
        return 'You cannot remove your own administrator role.';
      case 'AMBIGUOUS_PLATE':
        return 'More than one vehicle uses that plate. Ask the driver to book from their account.';
      case 'REFUND_NOT_ELIGIBLE':
        return 'Only a completed paid parking session can be refunded, and only for the full amount.';
      case 'PAYMENT_NOT_FOUND':
        return 'That payment was not found.';
      case 'VEHICLE_NOT_FOUND':
        return 'That plate is not registered. Enter it from the operator yard and choose car or bike.';
      case 'WALK_IN_HOLDER_MISSING':
        return 'The yard holder account is not ready. Manual entry cannot be saved yet.';
      case 'DRIVER_MUST_PAY':
        return 'This driver pays from their own phone. The exit opens after that payment.';
      case 'WALLET_NOT_FOUND':
        return 'The demo wallet for this vehicle is missing.';
      case 'NOT_AT_GATE':
        return 'This vehicle has not presented its QR pass at the entry gate yet.';
      case 'TOO_EARLY':
        return 'Too early. The gate accepts this pass from 15 minutes before the booked arrival.';
      case 'SENSOR_CONFIRMS_PARKING':
        return 'The bay sensor confirms parking once the vehicle is in the bay.';
      case 'BOOKED_BAY_PROTECTED':
        return 'This bay has an active reservation. Use an unreserved bay for standalone sensor scenarios.';
      case 'YARD_SENSOR_UNAVAILABLE':
        return 'The bay sensor cannot confirm this movement. Restore the sensor and retry.';
      case 'UNKNOWN_SENSOR':
        return 'No sensor is assigned to this bay.';
      case 'REQUEST_NOT_FOUND':
        return 'That vehicle is no longer waiting at the gate.';
      case 'INVALID_STATE':
        return 'That gate request was already decided.';
      case 'DUPLICATE_USE':
        return 'This pass was already used for entry.';
      default:
        return code;
    }
  }
}
