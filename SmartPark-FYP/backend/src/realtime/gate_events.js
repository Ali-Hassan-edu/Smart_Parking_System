import { SOCKET_EVENTS } from './socket_event_registry.js';

export const gateEvents = ["gate.authorized","gate.opened","gate.closed"].filter((name) => SOCKET_EVENTS.includes(name));
