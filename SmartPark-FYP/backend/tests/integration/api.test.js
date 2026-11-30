import request from 'supertest';
import { app } from '../../src/app.js';

describe('phase 1 API scaffold', () => {
  test('health reports a live process without claiming the database is connected', async () => {
    const response = await request(app).get('/health');
    expect(response.status).toBe(200);
    expect(response.body.success).toBe(true);
    expect(response.body.data.status).toBe('ok');
    expect(response.body.data.database).toBe('not-connected');
    expect(response.body.data.authentication).toBe('jwt');
  });

  test('login does not succeed when MongoDB is not connected', async () => {
    const response = await request(app).post('/api/auth/login').send({ email: 'driver.local@smartpark.test', password: 'x' });
    expect(response.status).toBe(503);
    expect(response.body.success).toBe(false);
    expect(response.body.error.code).toBe('DATABASE_UNAVAILABLE');
  });

  test('bookings fail closed before any handler runs', async () => {
    const response = await request(app).get('/api/bookings');
    expect(response.status).toBe(401);
    expect(response.body.success).toBe(false);
  });

  test('simulator controls fail closed', async () => {
    const response = await request(app).post('/api/simulator/start').send({});
    expect(response.status).toBe(401);
    expect(response.body.success).toBe(false);
  });
});
