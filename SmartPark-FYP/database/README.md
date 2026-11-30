# Database

MongoDB is the application database. A local server is a standalone instance. The booking overlap check updates one slot document atomically, so a replica set is not required. The process still listens when `MONGODB_URI` is empty or the server is down, and protected operations then fail instead of reporting success. Supervisor approval is still the project decision for treating MongoDB and Flutter Web as the submission architecture.

## Collections

- [users](schemas/users.md)
- [vehicles](schemas/vehicles.md)
- [facilities](schemas/facilities.md)
- [floors](schemas/floors.md)
- [zones](schemas/zones.md)
- [parking_slots](schemas/parking_slots.md)
- [parking_layouts](schemas/parking_layouts.md)
- [bookings](schemas/bookings.md)
- [tickets](schemas/tickets.md)
- [parking_sessions](schemas/parking_sessions.md)
- [gates](schemas/gates.md)
- [gate_events](schemas/gate_events.md)
- [pricing_rules](schemas/pricing_rules.md)
- [payments](schemas/payments.md)
- [wallets](schemas/wallets.md)
- [wallet_transactions](schemas/wallet_transactions.md)
- [receipts](schemas/receipts.md)
- [sensors](schemas/sensors.md)
- [sensor_events](schemas/sensor_events.md)
- [alerts](schemas/alerts.md)
- [notifications](schemas/notifications.md)
- [occupancy_snapshots](schemas/occupancy_snapshots.md)
- [predictions](schemas/predictions.md)
- [reports](schemas/reports.md)
- [audit_logs](schemas/audit_logs.md)

Parking history is derived from `parking_sessions` and is not a separate collection. Roles are fields on users; a `roles` Mongoose model exists only as a scaffold.

## Connection and seed

`npm run seed` in `backend` connects with `MONGODB_URI` and inserts the local demonstration accounts plus the SmartPark Central six-slot facility. It does not insert anything when MongoDB is down. The accounts use the local password recorded in `backend/src/seeds/demo_accounts.js`. That password is not a production credential.

Indexes are declared on the Mongoose models. See [indexes/README.md](indexes/README.md).

## Not done

- No migration has been applied. See [migrations/README.md](migrations/README.md).
- The diagram in [erd/README.md](erd/README.md) is still a proposal.
- Payments, sessions, and prediction collections are still unused.
