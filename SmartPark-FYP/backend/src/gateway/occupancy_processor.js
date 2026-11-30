import { HttpError } from '../http/http_error.js';
import { publish } from '../realtime/publisher.js';
import { Sensor } from '../modules/sensors/sensor.model.js';
import { ParkingSlot } from '../modules/slots/slot.model.js';
import { SensorEvent } from './sensor_event.model.js';

const READING_TYPES = new Set(['sensor.reading', 'occupancy.reading']);
const HEARTBEAT_TYPES = new Set(['sensor.heartbeat', 'heartbeat']);

function readingFrom(payload) {
  if (typeof payload.occupied === 'boolean') return payload.occupied ? 'occupied' : 'empty';
  if (payload.reading === 'occupied' || payload.reading === 'empty') return payload.reading;
  return null;
}

export async function processSensorEvent(event) {
  const existing = await SensorEvent.exists({ eventId: event.eventId });
  if (existing) {
    throw new HttpError(409, 'DUPLICATE_EVENT', 'This event has already been accepted.');
  }
  try {
    await SensorEvent.create({ ...event, timestamp: new Date(event.timestamp) });
  } catch (error) {
    if (error.code === 11000) {
      throw new HttpError(409, 'DUPLICATE_EVENT', 'This event has already been accepted.');
    }
    throw error;
  }
  try {
    return await applySensorEvent(event);
  } catch (error) {
    await SensorEvent.deleteOne({ eventId: event.eventId });
    throw error;
  }
}

async function applySensorEvent(event) {
  const sensor = await Sensor.findOne({ deviceId: event.deviceId });
  if (!sensor || sensor.facilityId !== event.facilityId) {
    throw new HttpError(403, 'UNKNOWN_SENSOR', 'The sensor is not registered for this facility.');
  }
  if (event.sequence <= sensor.lastSequence) {
    throw new HttpError(409, 'OUT_OF_ORDER', 'The event sequence is older than the last accepted reading.');
  }

  if (HEARTBEAT_TYPES.has(event.eventType)) {
    const updated = await Sensor.findOneAndUpdate(
      { _id: sensor._id, lastSequence: sensor.lastSequence },
      { lastSequence: event.sequence, lastHeartbeatAt: new Date(event.timestamp), healthStatus: 'healthy' },
      { returnDocument: 'after' },
    );
    if (!updated) {
      throw new HttpError(409, 'OUT_OF_ORDER', 'The sensor state changed before this event was stored.');
    }
    await ParkingSlot.updateOne({ _id: sensor.slotId }, { sensorHealth: 'healthy' });
    publish(event.facilityId, 'sensor.heartbeat', { deviceId: event.deviceId, slotId: sensor.slotId });
    return { accepted: true, confirmedOccupancy: updated.confirmedOccupancy, pendingCount: updated.pendingCount, changed: false };
  }

  if (!READING_TYPES.has(event.eventType)) {
    throw new HttpError(400, 'INVALID_EVENT', 'The event type is not accepted by the gateway.');
  }
  const reading = readingFrom(event.payload || {});
  if (!reading) {
    throw new HttpError(400, 'INVALID_READING', 'The reading must be occupied or empty.');
  }

  const current = await Sensor.findOne({ _id: sensor._id, lastSequence: sensor.lastSequence });
  if (!current) {
    throw new HttpError(409, 'OUT_OF_ORDER', 'The sensor state changed before this event was stored.');
  }

  const failed = ['fault', 'offline'].includes(current.healthStatus);
  const update = {
    lastSequence: event.sequence,
    lastRawReading: reading === 'occupied',
    lastReadingAt: new Date(event.timestamp),
    healthStatus: failed ? current.healthStatus : 'healthy',
  };
  let changed = false;

  if (reading === current.confirmedOccupancy) {
    update.pendingOccupancy = null;
    update.pendingCount = 0;
  } else if (reading === current.pendingOccupancy) {
    const nextCount = current.pendingCount + 1;
    if (nextCount >= 3) {
      if (reading === 'empty' && failed) {
        update.pendingOccupancy = reading;
        update.pendingCount = nextCount;
      } else {
        update.confirmedOccupancy = reading;
        update.pendingOccupancy = null;
        update.pendingCount = 0;
        changed = true;
      }
    } else {
      update.pendingOccupancy = reading;
      update.pendingCount = nextCount;
    }
  } else {
    update.pendingOccupancy = reading;
    update.pendingCount = 1;
  }

  const saved = await Sensor.findOneAndUpdate(
    { _id: sensor._id, lastSequence: sensor.lastSequence },
    update,
    { returnDocument: 'after' },
  );
  if (!saved) {
    throw new HttpError(409, 'OUT_OF_ORDER', 'The sensor state changed before this event was stored.');
  }
  await ParkingSlot.updateOne(
    { _id: sensor.slotId },
    changed
      ? { physicalOccupancy: reading, sensorHealth: saved.healthStatus }
      : { sensorHealth: saved.healthStatus },
  );
  publish(event.facilityId, 'sensor.reading', {
    deviceId: event.deviceId,
    slotId: sensor.slotId,
    confirmedOccupancy: saved.confirmedOccupancy,
    pendingCount: saved.pendingCount,
    changed,
  });
  if (changed) {
    publish(event.facilityId, 'slot.updated', {
      slotId: sensor.slotId,
      physicalOccupancy: reading,
    });
  }
  return {
    accepted: true,
    confirmedOccupancy: saved.confirmedOccupancy,
    pendingCount: saved.pendingCount,
    changed,
  };
}
