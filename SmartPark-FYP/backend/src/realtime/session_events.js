import { SOCKET_EVENTS } from './socket_event_registry.js';

export const sessionEvents = ["session.started","session.updated","session.completed"].filter((name) => SOCKET_EVENTS.includes(name));
