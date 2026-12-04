# Parking simulation specification

Audit date: 2026-12-03.

The live visit path is still the 960 by 420 painter in `twin_painter.dart`. Slot positions in Supabase use those numbers. The phone does not draw the yard.

The operator Live map now also runs a demonstration engine on a 1200 by 420 surface. It adds a 240-pixel waiting apron in front of the same bays, without moving the stored coordinates. One vehicle is checked at the gate at a time. Eight of a ten-vehicle run park. Two stop outside with a reason. The operator can assign each of those two a free bay inside the demonstration. That demonstration does not insert customer bookings. A real plate still goes through `staff_manual_entry`.

## Current layout

Forty bays, four rows of ten. Columns start at x = 48 and step by 90. Each bay is 72 wide.

| Row | Codes | Type | Top | Height |
| --- | --- | --- | --- | --- |
| North back | A-11 … A-20 | Car | 20 | 52 |
| North front | A-01 … A-10 | Car | 128 | 52 |
| South front | A-21 … A-30 | Car | 240 | 52 |
| South back | B-01 … B-10 | Motorcycle | 348 | 48 |

Column x for index `i` from 0 to 9 is `48 + i * 90`. Bay A-01 is column 0 of the north front. A-11 is column 0 of the north back. A-21 is column 0 of the south front. B-01 is column 0 of the bike row.

Painted lanes, from `twin_painter.dart`:

| Lane | Rectangle | Role |
| --- | --- | --- |
| Main lane | x 16, y 192, width 928, height 36 | Entry to exit. Center y = 210 |
| North aisle | x 28, y 84, width 904, height 28 | Between the two north rows |
| South aisle | x 28, y 306, width 904, height 28 | Between the south car row and the bike row |

Entry point: `(36, 210)`. Exit point: `(924, 210)`. The gate hinges are drawn at x = 72 and x = 888 on the main lane. Each bay draws its code and a status dot when sensors are shown. Free, reserved, and occupied use green, amber, and red. A car is a wide body. A motorcycle is a narrow body.

There is no painted queue outside the gate. Only 36 pixels sit to the left of the entry point, which cannot hold ten vehicles.

## Current path

`yard_design.dart` builds the path. `t` from 0 to 1 walks the polyline.

A bay whose center is within 80 pixels of y = 210, which is the two rows beside the main lane:

1. `(36, 210)` entry
2. `(bayCenterX, 210)` on the main lane
3. bay center

A bay farther away, which is the north back row and the bike row:

1. `(36, 210)` entry
2. `(bayLeft - 10, 210)` gutter on the main lane
3. `(bayLeft - 10, aisleY)` up or down the gutter
4. `(bayCenterX, aisleY)` along the aisle
5. bay center

`aisleY` is 100 when the bay is north of the lane and 320 when it is south. The gutter is the gap between columns so the vehicle does not drive through the front-row rectangle. Departure is that list reversed, ending at `(924, 210)`.

The operator dashboard plays this path for the selected visit after `staff_open_entry` or manual entry succeeds, then sends three sensor readings and confirms the bay. The live map samples the same path for every non-completed session. It does not decide authorization.

## Queue apron

The demonstration surface is 1200 wide. Stored bay coordinates stay on the 960-wide yard. The painter adds 240 to each bay, lane, and gate when it draws the demonstration, so the entry gate is at `(276, 210)`. The apron is the band x = 0 to 240.

Ten queue marks, single file, nose toward the gate, 22 pixels apart so the bodies do not overlap:

| Mark | Position |
| --- | --- |
| Q1, first to be checked | `(220, 210)` |
| Q2 | `(198, 210)` |
| Q3 | `(176, 210)` |
| Q4 | `(154, 210)` |
| Q5 | `(132, 210)` |
| Q6 | `(110, 210)` |
| Q7 | `(88, 210)` |
| Q8 | `(66, 210)` |
| Q9 | `(44, 210)` |
| Q10 | `(22, 210)` |

Only Q1 may approach the gate. The others move forward one mark when Q1 enters or is rejected. A rejected vehicle leaves the file and stops in the hold box `(22, 150)` or `(22, 270)`, with the reason beside it. It does not enter the lane.

## States

**Vehicle picture**

| State | Meaning | Where it is drawn |
| --- | --- | --- |
| Absent | Booked only | Nowhere |
| Queued | Arrival exists and has not been checked | Queue mark |
| Rejected | Server refused the token | Hold box, gate closed |
| Entering | Server accepted entry | Along the approach path |
| Parked | Bay confirmed occupied | Bay center |
| Exiting | Exit authorized and not yet complete | Along the departure path |
| Departed | Session completed | Removed |

**Bay**

| State | Rule |
| --- | --- |
| Available | No overlapping booking and physical occupancy empty |
| Reserved | A booking holds the interval. The sensor is still empty |
| Occupied | The vehicle is confirmed in the bay |
| Unavailable | `operational_availability` is out of service |

Reserved and occupied stay separate. A reservation must not paint the bay as physically full.

**Sensor**

| State | Rule |
| --- | --- |
| Empty | Confirmed empty |
| Vehicle detected | Readings are arriving and have not reached three matches |
| Occupied | Three matching occupied readings, then `confirm_vehicle_parked` |
| Error | `health_status` is fault, degraded, or offline |

The sensor does not store "reserved". Reservation is a booking.

**Authorization**

| State | Server result | Gate |
| --- | --- | --- |
| Pending | Not checked | Closed |
| Valid | Token matches, booking is confirmed, time window is open, vehicle matches, bay is still that booking | Opens, then the vehicle may move |
| Invalid | Unknown token | Closed |
| Expired | Outside the window or no-show | Closed |
| Cancelled | Booking cancelled | Closed |
| Used | Token already consumed | Closed |

The Flutter client must not decide that a token is valid. `present_own_ticket` and `staff_open_entry` decide. A second use of the same token fails on the server.

## Ten-vehicle scenario

The demonstration engine runs this order in memory. It reads which bays are free, reserved, occupied, or out of service. It does not create the ten bookings.

Setup:

- Eight demonstration vehicles with a booking id and a free bay of the matching type. Six are cars and two are motorcycles.
- Two vehicles with no valid token. One is marked already used. One is marked outside the arrival window.

Sequence:

1. All ten appear on Q10 through Q1. Nothing is inside the lane.
2. The yard checks Q1. If the token is valid, the entry gate opens, that vehicle follows `approach` to its own bay, the gate closes, and the other nine each move one mark forward.
3. The eight valid vehicles do this one at a time. Two moving vehicles are never on the same point. A vehicle does not start until the one ahead has left the main-lane entry segment.
4. Each of the two invalid vehicles reaches Q1, the gate stays closed, the reason is shown, and the vehicle moves to a hold box. The operator sees a notice.
5. The operator selects a held vehicle, picks a free bay of the same type, and confirms. That assignment is inside the demonstration. It does not call `staff_manual_entry` and it does not open a real gate record. A plate the operator types on Manual entry still does.
6. If both holds are admitted and free bays remain, all ten end parked in ten different bays.
7. If the yard has fewer free bays than vehicles still outside, the extra vehicles stay in the hold and the operator is told the yard is full. The count of reserved plus occupied bays never exceeds 40.

The same rules cover one car, one bike, a full yard, two drivers asking for one bay, an expired booking, a reused QR token, and a departure back along `departure`.

## Operator manual registration

Already true for a plate the operator types in:

- The operator chooses car or motorcycle and a free bay of that type.
- `staff_manual_entry` checks the plate, refuses a bay that is occupied or reserved, and refuses a vehicle that already has an open session.
- An unknown plate is stored on the yard account. A plate that already belongs to one driver keeps that driver.
- The session starts as arriving. The yard may then draw the vehicle and drive it in.
- A real driver's fee is paid from that driver's phone. The yard account is charged only for an unknown plate, through `staff_collect_demo_fee`.

The demonstration queue can assign a held DEMO vehicle to a free bay and then drive it in. That assignment does not write a booking. Reset demo clears only those in-memory vehicles.

## What must not be claimed

A real visit still moves only after `present_own_ticket`, `staff_open_entry`, or `staff_manual_entry`. The demonstration queue, hold boxes, and ten-vehicle order are a separate in-memory run. They do not grant parking access and they do not change customer rows. Two vehicles are not on the entry path at the same time. The signed-in browser walkthrough of that run has not been recorded in this file.
