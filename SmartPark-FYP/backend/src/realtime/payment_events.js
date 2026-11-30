import { SOCKET_EVENTS } from './socket_event_registry.js';

export const paymentEvents = ["payment.completed","payment.failed"].filter((name) => SOCKET_EVENTS.includes(name));
