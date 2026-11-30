# Entity relationships

Proposed, not finalized.

- A user has many vehicles, bookings, sessions, and one wallet.
- A facility has floors, zones, slots, gates, sensors, and pricing rules.
- A booking may become one session. A session may become one payment and one receipt.
- A slot has one current occupancy status and one sensor health status. Those are not the booking status.
- Simulation events are proposals until the device gateway accepts them.

The diagram files under documentation/diagrams are outlines for the report. They are not generated from the database.
