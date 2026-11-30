import { SOCKET_EVENTS } from './socket_event_registry.js';

export const sensorEvents = ["sensor.reading","sensor.heartbeat","sensor.offline","sensor.stuck","sensor.recalibrated"].filter((name) => SOCKET_EVENTS.includes(name));
