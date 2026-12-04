# Feature matrix

Status is what the code and the executed checks support. "Not tested" means the screen or call exists but this pass did not operate it.

| Area | Status | Notes |
| --- | --- | --- |
| Driver sign-in and registration | Built, not tested this pass | Public signup creates a driver. Phone builds have signed in during earlier work |
| Forgot password | Built, not tested this pass | The screen calls `sendPasswordReset`. Delivery to an outside inbox is not connected |
| Driver vehicles, booking, QR, pay, leave | Built, not tested this pass | Server functions exist. The phone is the driver app and does not draw the yard |
| Booking overlap protection | Working | Exclusion constraint rejected a second overlapping insert on 2026-12-03 |
| QR single use, expiry, cancellation | Working on the server | Expired, reused, and cancelled fixture bookings were rejected. The plaintext token is not stored |
| Operator entry | Working on the server | `staff_open_entry`. A driver received `FORBIDDEN` |
| Manual registration | Built, not tested this pass | `staff_manual_entry`. The yard button calls it for a rejected plate |
| Walk-in fee and exit | Working on the server | `FIX-01` was parked, charged on the yard wallet, exited, and the bay returned to empty |
| 40-bay yard | Working | 30 car bays and 10 motorcycle bays |
| Yard animation | Built, not tested this pass | One vehicle moves only after the server accepts. Pause, resume, and speed are local |
| Generate 5 and Generate 10 | Working on the server | Five returns 4 current and 1 expired. Ten returns 8 current, 1 expired, and 1 reused. Rows use the `FIX-` prefix |
| Reset demonstration | Working | Deletes `FIX-` bookings, payments, sessions, and vehicles. 13 other bookings remained |
| Admin dashboard | Partial | Live counts and several management screens call the server. A large set of routes is still a placeholder |
| Operator versus administrator | Partial | Roles come from `profiles`. The phone sends both staff roles to the web notice. A full web permission click-through was not done |
| Realtime | Partial | One channel refreshes slots, bookings, sessions, sensors, wallets, notifications, alerts, and gate events. Delay between two browsers was not measured |
| Email to an outside inbox | Not connected | Password reset and notifications stay inside Supabase or the in-app list |
