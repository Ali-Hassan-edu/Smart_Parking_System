import http from 'node:http';
import jwt from 'jsonwebtoken';
import request from 'supertest';
import mongoose from 'mongoose';
import { MongoMemoryServer } from 'mongodb-memory-server';
import { io as ioClient } from 'socket.io-client';
import { connectDatabase } from '../../src/config/database.js';
import { createApp } from '../../src/app.js';
import { attachSocketServer } from '../../src/realtime/socket_server.js';
import { seedDatabase } from '../../src/seeds/seed.js';
import { expireNoShows } from '../../src/modules/bookings/booking.service.js';
import { Booking } from '../../src/modules/bookings/booking.model.js';
import { ParkingSlot } from '../../src/modules/slots/slot.model.js';
import { Sensor } from '../../src/modules/sensors/sensor.model.js';

process.env.JWT_SECRET = 'phase2-test-secret';
process.env.JWT_EXPIRES_IN = '1h';

let memory;
let app;

async function registerDriver(email) {
  const response = await request(app).post('/api/auth/register').send({
    email,
    password: 'driver-pass-1',
    fullName: 'Test Driver',
  });
  expect(response.status).toBe(201);
  return response.body.data;
}

function hoursFromNow(hours) {
  return new Date(Date.now() + hours * 60 * 60 * 1000).toISOString();
}

beforeAll(async () => {
  memory = await MongoMemoryServer.create();
  const connected = await connectDatabase(memory.getUri());
  expect(connected.connected).toBe(true);
  app = createApp();
  await seedDatabase();
}, 120000);

afterAll(async () => {
  await mongoose.disconnect();
  if (memory) {
    await memory.stop();
  }
});

describe('authentication', () => {
  test('registers a driver and rejects a duplicate email', async () => {
    const session = await registerDriver('ada@smartpark.test');
    expect(session.user.role).toBe('driver');
    expect(session.token).toEqual(expect.any(String));
    const duplicate = await request(app).post('/api/auth/register').send({
      email: 'ada@smartpark.test',
      password: 'driver-pass-1',
      fullName: 'Ada Again',
    });
    expect(duplicate.status).toBe(409);
  });

  test('rejects self-assigned administrator registration', async () => {
    const response = await request(app).post('/api/auth/register').send({
      email: 'root@smartpark.test',
      password: 'driver-pass-1',
      fullName: 'Root',
      role: 'administrator',
    });
    expect(response.status).toBe(403);
  });

  test('logs in with valid credentials and rejects invalid credentials', async () => {
    const good = await request(app).post('/api/auth/login').send({
      email: 'driver.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    expect(good.status).toBe(200);
    expect(good.body.data.user.role).toBe('driver');
    const bad = await request(app).post('/api/auth/login').send({
      email: 'driver.local@smartpark.test',
      password: 'wrong-password',
    });
    expect(bad.status).toBe(401);
    expect(bad.body.error.code).toBe('INVALID_CREDENTIALS');
  });

  test('rejects an expired token', async () => {
    const token = jwt.sign(
      { sub: new mongoose.Types.ObjectId().toString(), role: 'driver', exp: Math.floor(Date.now() / 1000) - 30 },
      process.env.JWT_SECRET,
    );
    const response = await request(app).get('/api/auth/me').set('Authorization', 'Bearer ' + token);
    expect(response.status).toBe(401);
    expect(response.body.error.code).toBe('TOKEN_EXPIRED');
  });

  test('denies a driver access to administrative facility creation', async () => {
    const session = await registerDriver('no-admin@smartpark.test');
    const response = await request(app)
      .post('/api/admin/facilities')
      .set('Authorization', 'Bearer ' + session.token)
      .send({ name: 'Should Fail' });
    expect(response.status).toBe(403);
  });
});

describe('facility seed and vehicles', () => {
  test('seeds six slots, six sensors, and two gates', async () => {
    const admin = await request(app).post('/api/auth/login').send({
      email: 'admin.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    const facilities = await request(app)
      .get('/api/facilities')
      .set('Authorization', 'Bearer ' + admin.body.data.token);
    const central = facilities.body.data.find((item) => item.name === 'SmartPark Central');
    const slots = await request(app)
      .get('/api/facilities/' + central.id + '/slots')
      .set('Authorization', 'Bearer ' + admin.body.data.token);
    expect(slots.body.data).toHaveLength(6);
    expect(slots.body.data.map((slot) => slot.code).sort()).toEqual(['A-01', 'A-02', 'A-03', 'A-04', 'B-01', 'B-02']);
    expect(slots.body.data[0].physicalOccupancy).toBe('empty');
    expect(slots.body.data[0].reservationAvailability).toBe('available');
    expect(slots.body.data[0].operationalAvailability).toBe('available');
    expect(await Sensor.countDocuments({ facilityId: central.id })).toBe(6);
    const { Gate } = await import('../../src/modules/gates/gate.model.js');
    expect(await Gate.countDocuments({ facilityId: central.id })).toBe(2);
  });

  test('keeps vehicles private to their owner', async () => {
    const owner = await registerDriver('owner@smartpark.test');
    const other = await registerDriver('other@smartpark.test');
    const created = await request(app)
      .post('/api/vehicles')
      .set('Authorization', 'Bearer ' + owner.token)
      .send({ registrationNumber: 'abc 123', type: 'car', make: 'Test', model: 'One', color: 'Blue' });
    expect(created.status).toBe(201);
    expect(created.body.data.isDefault).toBe(true);
    const hidden = await request(app)
      .get('/api/vehicles/' + created.body.data.id)
      .set('Authorization', 'Bearer ' + other.token);
    expect(hidden.status).toBe(404);
  });
});

describe('bookings', () => {
  async function book(token, slotId, startHour, endHour, vehicleId) {
    return request(app)
      .post('/api/bookings')
      .set('Authorization', 'Bearer ' + token)
      .send({
        vehicleId,
        slotId,
        scheduledArrivalAt: hoursFromNow(startHour),
        scheduledDepartureAt: hoursFromNow(endHour),
      });
  }

  test('creates a booking and ticket, rejects overlap, allows back-to-back, and cancels', async () => {
    const first = await registerDriver('book-a@smartpark.test');
    const second = await registerDriver('book-b@smartpark.test');
    const vehicleA = await request(app).post('/api/vehicles').set('Authorization', 'Bearer ' + first.token).send({
      registrationNumber: 'BOOK A', type: 'car', make: 'A', model: 'Car', color: 'Red',
    });
    const vehicleB = await request(app).post('/api/vehicles').set('Authorization', 'Bearer ' + second.token).send({
      registrationNumber: 'BOOK B', type: 'car', make: 'B', model: 'Car', color: 'Green',
    });
    const admin = await request(app).post('/api/auth/login').send({
      email: 'admin.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    const facilities = await request(app).get('/api/facilities').set('Authorization', 'Bearer ' + admin.body.data.token);
    const central = facilities.body.data.find((item) => item.name === 'SmartPark Central');
    const slots = await request(app)
      .get('/api/facilities/' + central.id + '/slots')
      .set('Authorization', 'Bearer ' + admin.body.data.token);
    const slot = slots.body.data.find((item) => item.code === 'A-01');

    const created = await book(first.token, slot.id, 2, 3, vehicleA.body.data.id);
    expect(created.status).toBe(201);
    expect(created.body.data.status).toBe('confirmed');
    expect(created.body.data.ticket.token).toEqual(expect.any(String));
    expect(created.body.data.ticket.token).not.toContain(first.user.email);

    const overlap = await book(second.token, slot.id, 2.5, 4, vehicleB.body.data.id);
    expect(overlap.status).toBe(409);
    expect(overlap.body.error.code).toBe('BOOKING_CONFLICT');

    const backToBack = await book(second.token, slot.id, 3, 4, vehicleB.body.data.id);
    expect(backToBack.status).toBe(201);

    const cancelled = await request(app)
      .post('/api/bookings/' + created.body.data.id + '/cancel')
      .set('Authorization', 'Bearer ' + first.token);
    expect(cancelled.status).toBe(200);
    expect(cancelled.body.data.status).toBe('cancelled');

    const foreign = await request(app)
      .post('/api/bookings/' + backToBack.body.data.id + '/cancel')
      .set('Authorization', 'Bearer ' + first.token);
    expect(foreign.status).toBe(404);
  });

  test('accepts only one of several concurrent requests for the same interval', async () => {
    const admin = await request(app).post('/api/auth/login').send({
      email: 'admin.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    const facilities = await request(app).get('/api/facilities').set('Authorization', 'Bearer ' + admin.body.data.token);
    const central = facilities.body.data.find((item) => item.name === 'SmartPark Central');
    const slots = await request(app)
      .get('/api/facilities/' + central.id + '/slots')
      .set('Authorization', 'Bearer ' + admin.body.data.token);
    const slot = slots.body.data.find((item) => item.code === 'A-02');
    const attempts = await Promise.all(
      [0, 1, 2, 3, 4, 5].map(async (index) => {
        const driver = await registerDriver('race-' + index + '@smartpark.test');
        const vehicle = await request(app).post('/api/vehicles').set('Authorization', 'Bearer ' + driver.token).send({
          registrationNumber: 'RACE ' + index, type: 'car', make: 'Race', model: 'Car', color: 'Black',
        });
        return book(driver.token, slot.id, 5, 6, vehicle.body.data.id);
      }),
    );
    const created = attempts.filter((response) => response.status === 201);
    const conflicts = attempts.filter((response) => response.status === 409);
    expect(created).toHaveLength(1);
    expect(conflicts).toHaveLength(5);
  });

  test('expires a confirmed booking after the arrival hold', async () => {
    const driver = await registerDriver('noshow@smartpark.test');
    const vehicle = await request(app).post('/api/vehicles').set('Authorization', 'Bearer ' + driver.token).send({
      registrationNumber: 'LATE 1', type: 'car', make: 'Late', model: 'Car', color: 'White',
    });
    const admin = await request(app).post('/api/auth/login').send({
      email: 'admin.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    const facilities = await request(app).get('/api/facilities').set('Authorization', 'Bearer ' + admin.body.data.token);
    const central = facilities.body.data.find((item) => item.name === 'SmartPark Central');
    const slots = await request(app)
      .get('/api/facilities/' + central.id + '/slots')
      .set('Authorization', 'Bearer ' + admin.body.data.token);
    const slot = slots.body.data.find((item) => item.code === 'A-03');
    const created = await book(driver.token, slot.id, 1, 2, vehicle.body.data.id);
    await Booking.updateOne({ _id: created.body.data.id }, { holdDeadline: new Date(Date.now() - 1000) });
    const expired = await expireNoShows(new Date());
    expect(expired.map((item) => String(item._id))).toContain(created.body.data.id);
    const again = await expireNoShows(new Date());
    expect(again.map((item) => String(item._id))).not.toContain(created.body.data.id);
    const slotAfter = await ParkingSlot.findById(slot.id);
    expect(slotAfter.activeIntervals.some((interval) => interval.bookingId === created.body.data.id)).toBe(false);
  });
});

describe('sensor debounce', () => {
  async function operatorToken() {
    const response = await request(app).post('/api/auth/login').send({
      email: 'operator.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    return response.body.data.token;
  }

  async function reading(token, sequence, occupied, eventId) {
    const sensor = await Sensor.findOne({ deviceId: 'sensor-b-01' });
    return request(app)
      .post('/api/gateway/events')
      .set('Authorization', 'Bearer ' + token)
      .send({
        eventId,
        eventType: 'sensor.reading',
        source: 'flutter-simulator',
        facilityId: sensor.facilityId,
        deviceId: 'sensor-b-01',
        timestamp: new Date().toISOString(),
        sequence,
        schemaVersion: 1,
        payload: { occupied },
      });
  }

  test('confirms occupancy only on the third consecutive reading and resets on a contradiction', async () => {
    const token = await operatorToken();
    const first = await reading(token, 1, true, 'b01-1');
    const second = await reading(token, 2, true, 'b01-2');
    expect(first.body.data.confirmedOccupancy).toBe('empty');
    expect(second.body.data.confirmedOccupancy).toBe('empty');
    expect(second.body.data.pendingCount).toBe(2);
    const reset = await reading(token, 3, false, 'b01-3');
    expect(reset.body.data.confirmedOccupancy).toBe('empty');
    expect(reset.body.data.pendingCount).toBe(0);
    await reading(token, 4, true, 'b01-4');
    await reading(token, 5, true, 'b01-5');
    const third = await reading(token, 6, true, 'b01-6');
    expect(third.status).toBe(202);
    expect(third.body.data.changed).toBe(true);
    expect(third.body.data.confirmedOccupancy).toBe('occupied');
    const slot = await ParkingSlot.findOne({ sensorId: (await Sensor.findOne({ deviceId: 'sensor-b-01' }))._id.toString() });
    const stored = await ParkingSlot.findOne({ code: 'B-01', facilityId: (await Sensor.findOne({ deviceId: 'sensor-b-01' })).facilityId });
    expect(stored.physicalOccupancy).toBe('occupied');
    expect(slot || stored).toBeTruthy();
    await Sensor.updateOne(
      { deviceId: 'sensor-b-01' },
      { healthStatus: 'fault', pendingCount: 0, pendingOccupancy: null },
    );
    await reading(token, 8, false, 'b01-8');
    await reading(token, 9, false, 'b01-9');
    const blocked = await reading(token, 10, false, 'b01-10');
    expect(blocked.body.data.confirmedOccupancy).toBe('occupied');
    expect(blocked.body.data.changed).toBe(false);
  });

  test('rejects a duplicate event and an unknown sensor', async () => {
    const token = await operatorToken();
    const duplicate = await reading(token, 7, true, 'b01-6');
    expect(duplicate.status).toBe(409);
    expect(duplicate.body.error.code).toBe('DUPLICATE_EVENT');
    const unknown = await request(app)
      .post('/api/gateway/events')
      .set('Authorization', 'Bearer ' + token)
      .send({
        eventId: 'missing-sensor',
        eventType: 'sensor.reading',
        source: 'flutter-simulator',
        facilityId: 'missing',
        deviceId: 'sensor-does-not-exist',
        timestamp: new Date().toISOString(),
        sequence: 1,
        schemaVersion: 1,
        payload: { occupied: true },
      });
    expect(unknown.status).toBe(403);
  });
});

describe('realtime', () => {
  test('delivers a persisted slot update to the facility room within two seconds', async () => {
    const admin = await request(app).post('/api/auth/login').send({
      email: 'admin.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    const facilities = await request(app).get('/api/facilities').set('Authorization', 'Bearer ' + admin.body.data.token);
    const central = facilities.body.data.find((item) => item.name === 'SmartPark Central');
    const server = http.createServer(app);
    attachSocketServer(server);
    await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
    const port = server.address().port;
    const socket = ioClient('http://127.0.0.1:' + port, { auth: { token: admin.body.data.token }, transports: ['websocket'] });
    await new Promise((resolve, reject) => {
      socket.on('connect', resolve);
      socket.on('connect_error', reject);
    });
    await new Promise((resolve) => socket.emit('facility.join', central.id, resolve));
    const received = new Promise((resolve, reject) => {
      const timer = setTimeout(() => reject(new Error('slot.updated was not received within 2000ms')), 2000);
      socket.on('slot.updated', (payload) => {
        clearTimeout(timer);
        resolve(payload);
      });
    });
    const operator = await request(app).post('/api/auth/login').send({
      email: 'operator.local@smartpark.test',
      password: 'local-demo-only-not-a-real-password',
    });
    const sensor = await Sensor.findOne({ deviceId: 'sensor-b-02' });
    for (let sequence = 1; sequence <= 3; sequence += 1) {
      const response = await request(app).post('/api/gateway/events').set('Authorization', 'Bearer ' + operator.body.data.token).send({
        eventId: 'b02-' + sequence,
        eventType: 'sensor.reading',
        source: 'flutter-simulator',
        facilityId: sensor.facilityId,
        deviceId: 'sensor-b-02',
        timestamp: new Date().toISOString(),
        sequence,
        schemaVersion: 1,
        payload: { occupied: true },
      });
      expect(response.status).toBe(202);
    }
    const payload = await received;
    expect(payload.physicalOccupancy).toBe('occupied');
    socket.close();
    await new Promise((resolve) => server.close(resolve));
  });
});
