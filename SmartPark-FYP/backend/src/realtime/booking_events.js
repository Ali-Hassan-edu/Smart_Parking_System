import { SOCKET_EVENTS } from './socket_event_registry.js';

export const bookingEvents = ["booking.created","booking.cancelled","booking.expired","booking.checked_in"].filter((name) => SOCKET_EVENTS.includes(name));
