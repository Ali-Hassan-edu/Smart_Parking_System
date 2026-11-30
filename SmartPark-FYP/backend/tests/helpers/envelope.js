export function sampleEnvelope(overrides = {}) {
  return {
    eventId: 'evt-demo-1',
    eventType: 'sensor.reading',
    source: 'flutter-simulator',
    facilityId: 'demo-facility',
    deviceId: 'sensor-a-01',
    timestamp: '2026-01-01T00:00:00.000Z',
    sequence: 1,
    schemaVersion: 1,
    payload: { occupied: true },
    ...overrides,
  };
}
