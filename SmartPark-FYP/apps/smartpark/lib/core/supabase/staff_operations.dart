import 'package:smartpark/core/supabase/supabase_gateway.dart';

class StaffOperations {
  const StaffOperations();

  Future<String> saveFacility({
    String? id,
    required String name,
    required String address,
    required String timezone,
    required String opensAt,
    required String closesAt,
    required String status,
  }) async {
    final result = await _call('admin_save_facility', {
      'p_id': id,
      'p_name': name,
      'p_address': address,
      'p_timezone': timezone,
      'p_opens_at': opensAt,
      'p_closes_at': closesAt,
      'p_status': status,
    });
    return '$result';
  }

  Future<String> saveFloor({
    String? id,
    required String facilityId,
    required String name,
    required int levelIndex,
  }) async {
    final result = await _call('admin_save_floor', {
      'p_id': id,
      'p_facility_id': facilityId,
      'p_name': name,
      'p_level_index': levelIndex,
    });
    return '$result';
  }

  Future<String> saveZone({
    String? id,
    required String facilityId,
    required String floorId,
    required String code,
    required String name,
    required String vehicleClass,
  }) async {
    final result = await _call('admin_save_zone', {
      'p_id': id,
      'p_facility_id': facilityId,
      'p_floor_id': floorId,
      'p_code': code,
      'p_name': name,
      'p_vehicle_class': vehicleClass,
    });
    return '$result';
  }

  Future<String> saveSlot({
    String? id,
    required String facilityId,
    required String floorId,
    required String zoneId,
    required String code,
    required String slotType,
    required String availability,
    required int widthCm,
    required int lengthCm,
    required Map<String, dynamic> geometry,
  }) async {
    final result = await _call('admin_save_slot', {
      'p_id': id,
      'p_facility_id': facilityId,
      'p_floor_id': floorId,
      'p_zone_id': zoneId,
      'p_code': code,
      'p_slot_type': slotType,
      'p_operational_availability': availability,
      'p_width_cm': widthCm,
      'p_length_cm': lengthCm,
      'p_geometry': geometry,
    });
    return '$result';
  }

  Future<String> saveGate({
    String? id,
    required String facilityId,
    required String code,
    required String direction,
    required Map<String, dynamic> geometry,
  }) async {
    final result = await _call('admin_save_gate', {
      'p_id': id,
      'p_facility_id': facilityId,
      'p_code': code,
      'p_direction': direction,
      'p_geometry': geometry,
    });
    return '$result';
  }

  Future<void> assignSensor({required String slotId, required String deviceId}) {
    return _call('admin_assign_sensor', {
      'p_slot_id': slotId,
      'p_device_id': deviceId,
    });
  }

  Future<String> savePricingRule({
    String? id,
    required String facilityId,
    required String vehicleClass,
    required int firstHourMinor,
    required int nextHourMinor,
    required int minimumFeeMinor,
    String? peakStart,
    String? peakEnd,
    required int peakMultiplierBps,
    required DateTime effectiveFrom,
    required bool enabled,
  }) async {
    final result = await _call('admin_save_pricing_rule', {
      'p_id': id,
      'p_facility_id': facilityId,
      'p_vehicle_class': vehicleClass,
      'p_first_hour_minor': firstHourMinor,
      'p_next_hour_minor': nextHourMinor,
      'p_minimum_fee_minor': minimumFeeMinor,
      'p_peak_start': peakStart,
      'p_peak_end': peakEnd,
      'p_peak_multiplier_bps': peakMultiplierBps,
      'p_effective_from': effectiveFrom.toUtc().toIso8601String(),
      'p_enabled': enabled,
    });
    return '$result';
  }

  Future<void> setProfile({
    required String userId,
    required String role,
    required String status,
  }) {
    return _call('admin_set_profile', {
      'p_user_id': userId,
      'p_role': role,
      'p_status': status,
    });
  }

  Future<void> assignOperator({
    required String userId,
    required String facilityId,
    required bool grant,
  }) {
    return _call('admin_assign_operator', {
      'p_user_id': userId,
      'p_facility_id': facilityId,
      'p_grant': grant,
    });
  }

  Future<void> cancelBooking(String bookingId) {
    return _call('staff_cancel_booking', {'p_booking_id': bookingId});
  }

  Future<void> updateAlert({required String alertId, required String status}) {
    return _call('staff_update_alert', {
      'p_alert_id': alertId,
      'p_status': status,
    });
  }

  Future<void> recalibrateSensor(String sensorId) {
    return _call('staff_recalibrate_sensor', {'p_sensor_id': sensorId});
  }

  Future<Map<String, dynamic>> registerWalkIn({
    required String slotId,
    required String plate,
    required DateTime arrival,
    required DateTime departure,
  }) async {
    final result = await _call('register_walk_in', {
      'p_slot_id': slotId,
      'p_plate': plate,
      'p_arrival': arrival.toUtc().toIso8601String(),
      'p_departure': departure.toUtc().toIso8601String(),
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> manualEntry({
    required String slotId,
    required String plate,
    required String vehicleType,
  }) async {
    final result = await _call('staff_manual_entry', {
      'p_slot_id': slotId,
      'p_plate': plate,
      'p_vehicle_type': vehicleType,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> prepareGateFixture({int count = 10}) async {
    final result = await _call('staff_prepare_gate_fixture', {'p_count': count});
    return Map<String, dynamic>.from(result as Map);
  }

  Future<void> clearGateFixture() {
    return _call('staff_clear_gate_fixture', {});
  }

  Future<void> rejectEntry({required String requestId, required String reason}) {
    return _call('staff_reject_entry', {'p_request_id': requestId, 'p_reason': reason});
  }

  Future<void> noteEntryDenial({required String bookingId, required String reason}) {
    return _call('staff_note_entry_denial', {
      'p_booking_id': bookingId,
      'p_reason': reason,
    });
  }

  Future<void> saveSimulatorSettings({
    required String facilityId,
    required int heartbeatSeconds,
    required int stuckHours,
  }) {
    return _call('admin_save_simulator_settings', {
      'p_facility_id': facilityId,
      'p_heartbeat_seconds': heartbeatSeconds,
      'p_stuck_hours': stuckHours,
    });
  }

  Future<Map<String, dynamic>> operationalReport({
    required String facilityId,
    DateTime? from,
    DateTime? to,
  }) async {
    final result = await _call('staff_operational_report', {
      'p_facility_id': facilityId,
      'p_from': from?.toUtc().toIso8601String(),
      'p_to': to?.toUtc().toIso8601String(),
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<Map<String, dynamic>> issueRefund({
    required String paymentId,
    required String reason,
  }) async {
    final result = await _call('issue_simulated_refund', {
      'p_payment_id': paymentId,
      'p_reason': reason,
    });
    return Map<String, dynamic>.from(result as Map);
  }

  Future<dynamic> _call(String name, Map<String, dynamic> params) {
    return SupabaseGateway.guard(() {
      return SupabaseGateway.requireClient().rpc(name, params: params);
    });
  }
}
