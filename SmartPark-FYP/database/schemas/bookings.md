# bookings

Reservations. Overlap prevention needs an atomic server operation and is not implemented.

Phase 1 provides a Mongoose scaffold only. No migration has created this collection, and no API writes to it.

Timestamps that are persisted later must be UTC. Money fields use integer minor units.
