import bcrypt from 'bcryptjs';
import { demoAccounts } from './demo_accounts.js';
import { User } from '../modules/users/user.model.js';
import { Facility } from '../modules/facilities/facility.model.js';
import { Floor } from '../modules/floors/floor.model.js';
import { Zone } from '../modules/zones/zone.model.js';
import { ParkingSlot } from '../modules/slots/slot.model.js';
import { Sensor } from '../modules/sensors/sensor.model.js';
import { Gate } from '../modules/gates/gate.model.js';

const SLOT_LAYOUT = [
  { code: 'A-01', slotType: 'car', zone: 'A', x: 40, y: 40 },
  { code: 'A-02', slotType: 'car', zone: 'A', x: 140, y: 40 },
  { code: 'A-03', slotType: 'car', zone: 'A', x: 240, y: 40 },
  { code: 'A-04', slotType: 'car', zone: 'A', x: 340, y: 40 },
  { code: 'B-01', slotType: 'motorcycle', zone: 'B', x: 40, y: 200 },
  { code: 'B-02', slotType: 'motorcycle', zone: 'B', x: 140, y: 200 },
];

export async function seedDatabase() {
  const passwordHash = await bcrypt.hash('local-demo-only-not-a-real-password', 12);
  for (const account of demoAccounts) {
    await User.updateOne(
      { email: account.email },
      {
        $setOnInsert: {
          email: account.email,
          fullName: account.role + ' local',
          passwordHash,
          role: account.role,
          status: 'active',
        },
      },
      { upsert: true },
    );
  }

  let facility = await Facility.findOne({ name: 'SmartPark Central' });
  if (!facility) {
    facility = await Facility.create({
      name: 'SmartPark Central',
      address: 'Demonstration facility',
    });
  }
  const facilityId = String(facility._id);

  let floor = await Floor.findOne({ facilityId, name: 'Ground Floor' });
  if (!floor) {
    floor = await Floor.create({ facilityId, name: 'Ground Floor', level: 0 });
  }
  const floorId = String(floor._id);

  const zones = {};
  for (const zone of [
    { name: 'Zone A', kind: 'car' },
    { name: 'Zone B', kind: 'motorcycle' },
  ]) {
    let record = await Zone.findOne({ facilityId, name: zone.name });
    if (!record) {
      record = await Zone.create({ facilityId, floorId, name: zone.name, kind: zone.kind });
    }
    zones[zone.kind === 'car' ? 'A' : 'B'] = String(record._id);
  }

  for (const layout of SLOT_LAYOUT) {
    const deviceId = 'sensor-' + layout.code.toLowerCase();
    let slot = await ParkingSlot.findOne({ facilityId, code: layout.code });
    if (!slot) {
      slot = await ParkingSlot.create({
        facilityId,
        floorId,
        zoneId: zones[layout.zone],
        code: layout.code,
        slotType: layout.slotType,
        geometry: { x: layout.x, y: layout.y, width: 80, height: 48 },
        physicalOccupancy: 'empty',
        reservationAvailability: 'available',
        operationalAvailability: 'available',
        sensorHealth: 'unknown',
      });
    }
    let sensor = await Sensor.findOne({ deviceId });
    if (!sensor) {
      sensor = await Sensor.create({
        facilityId,
        slotId: String(slot._id),
        deviceId,
        confirmedOccupancy: 'empty',
        pendingCount: 0,
        lastSequence: 0,
      });
      slot.sensorId = String(sensor._id);
      await slot.save();
    }
  }

  for (const gate of [
    { code: 'ENTRY', direction: 'entry', x: 20, y: 140 },
    { code: 'EXIT', direction: 'exit', x: 460, y: 140 },
  ]) {
    const existing = await Gate.findOne({ facilityId, code: gate.code });
    if (!existing) {
      await Gate.create({
        facilityId,
        code: gate.code,
        direction: gate.direction,
        status: 'closed',
        position: { x: gate.x, y: gate.y },
      });
    }
  }

  return { facilityId };
}
