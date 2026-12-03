# SmartPark Supabase

The hosted development project is `SmartPark-FYP` (`azuztpwamqcefczggxpf`), region `ap-northeast-1`, Postgres 17.

These SQL files were applied to that project through the Supabase connection. The Node.js API under `backend/` is still in the repository and is no longer the selected authority.

## Applied database work

- Tables for profiles, facilities, the six-slot layout, bookings, tickets, sessions, the demo wallet, virtual sensors, alerts, and demonstration occupancy snapshots.
- Row Level Security is enabled on every new public table.
- Anonymous clients can read facilities, slots, gates, pricing, sensor health, and `slot_board`.
- Anonymous clients cannot read profiles or wallets. A live request for wallets and profiles returned HTTP 401.
- `create_booking`, `cancel_booking`, `process_sensor_event`, `authorize_entry`, `quote_booking`, and `add_demo_funds` check the signed-in user before they change data.
- Checkout freezes a fee for 10 minutes through `quote_checkout`. `pay_parking_session` debits the demo wallet once. `authorize_exit` requires that payment. `complete_parking_session` requires the bay to be empty and then writes the receipt. Exit does not add a second charge.
- Booking overlap uses a half-open `tstzrange` exclusion constraint, so equal endpoints can sit back to back.
- Public registration inserts a driver profile and an empty wallet. The profile trigger ignores any role sent by the user.
- `btree_gist` was moved to the `extensions` schema.

## Not done

Demo driver, operator, and administrator auth users are not created. Sign up in the app, then promote a profile from the Supabase SQL editor as the database owner:

```sql
update public.profiles
set role = 'operator'
where email = 'operator@example.com';

insert into public.user_facility_access (user_id, facility_id)
select id, '11111111-1111-4111-8111-111111111111'
from public.profiles
where email = 'operator@example.com';
```

Use `administrator` for the admin account. Do not store a password in SQL.

`expire_no_shows()` runs every minute as the hosted job `expire-smartpark-no-shows`. It is not granted to signed-in users. Edge Functions, receipt storage, and most Flutter screens are not migrated yet.

Flutter authentication, facilities, slots, vehicles, bookings, and tickets call this project. The simulator still posts sensor events to the old Node gateway. `slot_window_available` checks a window without revealing who holds it. `reissue_ticket` gives the booking owner a new QR token because only the hash is stored.
