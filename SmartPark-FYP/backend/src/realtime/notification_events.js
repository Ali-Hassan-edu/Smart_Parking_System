import { SOCKET_EVENTS } from './socket_event_registry.js';

export const notificationEvents = ["notification.created"].filter((name) => SOCKET_EVENTS.includes(name));
