# Socket events

Phase 1 rejects every Socket.io connection in `backend/src/realtime/socket_auth.js`. No event is broadcast.

Future rooms are facility-specific (`facility:{facilityId}`) and require an authenticated socket. Payloads must not include passwords, tokens, or wallet secrets.

Canonical names live in `backend/src/realtime/socket_event_registry.js` and `apps/smartpark/lib/core/constants/socket_events.dart`.

| Event | Future meaning |
| --- | --- |
| slot.updated | A confirmed slot change was accepted by the device gateway. |
| booking.created | A reservation was stored. |
| booking.cancelled | A reservation was cancelled. |
| booking.expired | A no-show hold elapsed. |
| booking.checked_in | A reservation became an active session. |
| session.started | Entry was authorized and the session opened. |
| session.updated | An active session changed. |
| session.completed | Exit was authorized and the session closed. |
| gate.authorized | The backend authorized a virtual gate. Animation is separate. |
| gate.opened | The virtual gate animation opened after authorization. |
| gate.closed | The virtual gate animation closed. |
| sensor.reading | A virtual occupancy reading was observed. |
| sensor.heartbeat | A virtual sensor reported liveness. |
| sensor.offline | Heartbeats stopped. |
| sensor.stuck | Readings no longer change. |
| sensor.recalibrated | An operator requested recalibration. |
| payment.completed | A simulated wallet payment was recorded once. |
| payment.failed | A simulated payment was rejected. |
| parking.full | The facility has no available bays. |
| notification.created | A user notification was stored. |
| simulation.started | A demonstration scenario started. |
| simulation.paused | The simulation clock paused. |
| simulation.resumed | The simulation clock resumed. |
| simulation.reset | The demonstration returned to its initial layout. |
| simulation.event_queued | A simulator event was stored locally while disconnected. |
| simulation.event_replayed | A queued event was submitted after reconnect. |

The Flutter simulator proposes events. The Node gateway remains responsible for validation and confirmed parking state.
