# FYP demonstration guide

Use the browser, not the phone, for the yard. Sign in as the operator and open **Open the yard simulation**.

## Repeatable gate test

1. Press **Reset demo** if a previous `FIX-` run is still listed.
2. Press **Generate 10**, then **Start**. Authorization test does both steps.
3. Eight vehicles are checked in by the server and drive in one at a time. Two stay outside. One is past the arrival hold. One has already used its pass.
4. Select each rejected plate, choose a free bay of the same type, and press **Confirm registration**.
5. After a vehicle is parked, select it and press **Exit selected** to collect the demo fee, leave, and free the bay.
6. Press **Reset demo** before the next showing. This deletes only `FIX-` rows.

Generate 5 creates four current cars and one expired hold. It does not start the gate until you press Start.

Pause, Resume, and the speed slider affect only the animation clock. They do not change the server.

## What the audience can trust

The server, not the browser, accepts or rejects each pass. A reservation does not draw a car in a bay. The sensor dot becomes occupied only after three matching readings and the parked confirmation. The bay becomes empty only after the exit readings and completion.

## What not to claim during the presentation

Do not say every admin page is finished. Placeholder pages are still in the sidebar. Do not say an email was delivered to an outside inbox. Do not quote a two-browser delay; that measurement has not been taken. The ten-vehicle drive has been prepared and judged on the server. Record one Chrome run before describing the animation as something the audience already saw.
