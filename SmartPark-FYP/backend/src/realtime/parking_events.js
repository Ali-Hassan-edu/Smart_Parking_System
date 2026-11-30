import { SOCKET_EVENTS } from './socket_event_registry.js';

export const parkingEvents = ["slot.updated","parking.full"].filter((name) => SOCKET_EVENTS.includes(name));
