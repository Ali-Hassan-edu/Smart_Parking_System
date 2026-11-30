export const scenarios = [
  'normal_parking',
  'vehicle_entry',
  'vehicle_exit',
  'walk_in',
  'full_capacity',
  'booking_conflict',
  'no_show',
  'overstay',
  'invalid_ticket',
  'false_reading',
  'noisy_sensor',
  'offline_sensor',
  'stuck_sensor',
  'delayed_heartbeat',
  'offline_connection',
  'event_replay',
  'duplicate_event',
  'payment_failure',
].map((id) => ({ id, enabled: false }));

export function runScenario(id) {
  const scenario = scenarios.find((item) => item.id === id);
  if (!scenario) {
    throw new Error('Unknown scenario ' + id);
  }
  throw new Error('Scenario ' + id + ' is registered but not executable in Phase 1.');
}
