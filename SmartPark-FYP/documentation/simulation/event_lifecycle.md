# Event lifecycle

Proposed sequence:

1. The Flutter simulator creates an envelope: eventId, eventType, source, facilityId, deviceId, timestamp, sequence, schemaVersion, payload.
2. If the device is offline, the envelope is stored locally.
3. On reconnect, envelopes are submitted in sequence order.
4. The gateway checks the shape, then later checks duplicates, debounce, and authorization.
5. Only an accepted result changes confirmed occupancy, gate state, or a session.
6. Socket.io later notifies authenticated clients in the facility room.

Phase 1 stops at step 4's shape check and responds 501. Nothing is stored.
