# Simulation engine

The operator Live map runs one demonstration engine. Open it from the operator dashboard with **Open the yard simulation**, or from **Live map**.

The engine lives in `apps/smartpark/lib/features/simulation/domain/simulation_engine.dart`. The yard is drawn by `simulation_painter.dart` and controlled by `simulation_stage.dart`.

## What it changes, and what it does not

The demonstration reads the bays already loaded for the facility. A bay that is reserved, occupied, or out of service is not offered. **Reset demo** deletes only bookings, payments, sessions, and yard-account vehicles whose reference or plate starts with `FIX-`. Other bookings, profiles, wallets, and the 40 bays stay.

Entry is still `present_own_ticket`, `staff_open_entry`, or `staff_manual_entry`. **Start** calls `staff_open_entry`. **Confirm registration** calls `staff_manual_entry`. The yard does not invent an authorization. A driver still arrives with `present_own_ticket`.

## Layout

Stored bay coordinates stay on the 960 by 420 yard. The demonstration draws them 240 pixels to the right, so the full surface is 1200 by 420 and the bays are not stretched. The waiting apron is the left band.

- Entry gate: `(276, 210)`
- Exit gate: `(1164, 210)`
- Queue marks: `(220, 210)` then 22 pixels back, ten marks
- Hold boxes: `(22, 150)` and `(22, 270)`

Paths use the same lane, gutter, and aisle rules as the live visit. A far bay goes along the main lane, then the gutter, then the aisle, then into the bay. The vehicle starts from its current queue position, so the first segment is driven rather than jumped.

## One clock

`tick` is the only thing that moves a vehicle. The painter does not run its own animation.

Each vehicle has an id, plate, driver id, booking id, type, token flag, bay, position, and motion. Motion runs from queued through verifying, authorized or rejected, then entering, moving, parking, and parked. A departure uses exiting and then completed.

The gate is closed, opening, open, or closing. Only one vehicle is on a path at a time. The next vehicle is not checked until a rejected vehicle has reached its hold box and the gate is closed again.

## The ten-vehicle run

**Authorization test** asks the server to create ten yard-account bookings, `FIX-01` through `FIX-10`. It does not authorize them in the browser.

- `FIX-01` through `FIX-08` have a current booking and an unused ticket. Six are cars and two are motorcycles.
- `FIX-09` is outside the arrival hold.
- `FIX-10` has a ticket that is already marked used.

**Start** sends each queued booking to `staff_open_entry`. The server accepts the eight and rejects the two. The rejected plates stay outside with the server reason. Select one, choose a free bay, and press **Confirm registration**. That calls `staff_manual_entry`, then the vehicle drives to the bay the server assigned.

**Generate 5** asks the server for four current bookings and one expired hold. **Generate 10** asks for eight current bookings (six cars and two motorcycles), one expired hold, and one already-used ticket. Neither button starts the gate. **Authorization test** creates the ten and presses Start for you.

**Exit selected** is available on a parked vehicle. The server confirms the bay, collects the yard-account demo fee, and authorizes the exit. The vehicle then drives out. Three empty sensor readings and `complete_parking_session` run when that drive finishes.

**Reset demo** calls `staff_clear_gate_fixture`. It deletes only `FIX-` bookings, their payments, sessions, and yard-account vehicles. Other bookings stay.

A real driver booking also appears in this queue. **Start** will ask the server about that booking too. A reservation still does not draw a car in the bay until entry is authorized. The occupied and available numbers on the yard are counted from the loaded bays. They are not fixed text, and they do not replace the live Total, Free, Reserved, and Occupied chips.

**Pause**, **Resume**, and **Speed** only change the animation clock.

## Sensors

When the animation reaches the bay, the yard sends three occupied readings through `process_sensor_event` and then calls `confirm_vehicle_parked`. That is the same occupancy the dashboards read. The dot on the bay shows the local sensor mark while the drive is in progress. A bay that is out of service is not assigned.
