# System user guide

SmartPark is one Flutter application. The phone is for drivers. Administrators and operators use the same application in the browser. Supabase is the authority for bookings, tickets, occupancy, and payments. Payments are demo-wallet entries.

## Driver

1. Register or sign in.
2. Add a car or a motorcycle.
3. On Parking bays, choose a free bay. The reservation is saved on the server and the confirmation screen opens.
4. Open the pass. The QR code is the token stored on this phone. The database stores only the hash.
5. At the facility, tap I'm here. The server checks the token. The animated vehicle appears in the browser yard only after that check succeeds.
6. Pay the demo-wallet fee, then tap Leave. The server completes the visit and frees the bay.

A driver who opens an administrator or operator address on the phone is sent to a notice that staff work in the browser.

## Operator

Sign in through Staff sign in on the web, then open the yard simulation.

The queue lists confirmed bookings. Start sends each one to the server. A valid pass enters and drives to its bay. An expired, reused, or cancelled pass stays outside with the reason. Confirm registration on a rejected plate calls manual entry and then drives that vehicle to the bay the server assigned.

For a parked visit, Exit selected collects the yard-account fee when the vehicle belongs to that account, authorizes the exit, plays the departure, and releases the bay after three empty sensor readings.

## Administrator

The web sidebar opens facilities, bays, reservations, sessions, sensors, users, and reports that are already connected. A page that says the section is not part of the current facility flow has no behavior yet.

## Demonstration data

Generate 5, Generate 10, Authorization test, and Reset demo use plates and references that start with `FIX-`. Reset demo does not delete other bookings.
