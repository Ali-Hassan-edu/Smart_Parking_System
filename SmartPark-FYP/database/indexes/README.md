# Indexes

Mongoose creates these indexes when the API connects. The foundation tests ran against that connection.

- Unique index on `users.email`.
- Unique compound index on `vehicles.userId` and `vehicles.registrationNumber`.
- Unique compound index on `parking_slots.facilityId` and `parking_slots.code`.
- Unique index on `sensors.deviceId`.
- Unique compound index on `gates.facilityId` and `gates.code`.
- Index on `bookings.userId`, `bookings.facilityId`, `bookings.slotId`, and `bookings.status` plus `holdDeadline`.
- Unique index on `tickets.bookingId` and `tickets.token`.
- Unique index on `sensor_events.eventId`.

Overlapping reservations are rejected by an atomic update of `parking_slots.activeIntervals`, not by a unique time-range index. That update does not need a replica set. MongoDB is used as a standalone instance for local development.
