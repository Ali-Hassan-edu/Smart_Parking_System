import { SOCKET_EVENTS } from './socket_event_registry.js';

export const simulationEvents = ["simulation.started","simulation.paused","simulation.resumed","simulation.reset","simulation.event_queued","simulation.event_replayed"].filter((name) => SOCKET_EVENTS.includes(name));
