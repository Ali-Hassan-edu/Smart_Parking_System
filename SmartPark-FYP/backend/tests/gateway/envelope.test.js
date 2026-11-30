import request from 'supertest';
import { app } from '../../src/app.js';

const validEvent = {
  eventId: 'evt-demo-1',
  eventType: 'sensor.reading',
  source: 'flutter-simulator',
  facilityId: 'demo-facility',
  deviceId: 'sensor-a-01',
  timestamp: '2026-01-01T00:00:00.000Z',
  sequence: 1,
  schemaVersion: 1,
  payload: { occupied: true },
};

describe('device gateway', () => {
  test('rejects an envelope that is missing required fields', async () => {
    const response = await request(app).post('/api/gateway/events').send({ eventId: 'only-id' });
    expect(response.status).toBe(400);
    expect(response.body.success).toBe(false);
  });

  test('requires an operator or administrator token before accepting an event', async () => {
    const response = await request(app).post('/api/gateway/events').send(validEvent);
    expect(response.status).toBe(401);
    expect(response.body.success).toBe(false);
  });
});
