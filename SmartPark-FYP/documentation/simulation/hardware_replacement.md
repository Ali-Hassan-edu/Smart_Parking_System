# Hardware replacement

There is no Arduino, ESP32, infrared sensor, RFID reader, or servo in this project. Each physical device is a virtual device:

- Occupancy sensor: a boolean reading plus health.
- Gate: an authorization result and a separate animation.
- Status LED: a color derived from slot status.
- Availability display: a count derived from confirmed empty bays.

The Flutter painters draw these. They do not talk to serial ports.
