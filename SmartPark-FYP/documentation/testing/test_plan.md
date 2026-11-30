# Test plan

Run now:

- `flutter test` for the clock, validators, currency format, the create-booking throw, and placeholder widgets.
- `npm test` for health, the 501 login, the 401 booking list, the gateway envelope, the disabled jobs, and the Node clock.

Skipped on purpose until the behaviour exists:

booking conflicts, back-to-back reservations, the 15-minute no-show, three matching readings, contradictory reset, heartbeat failure, stuck sensor, gate authorization, invalid ticket, duplicate events, queue persistence, offline replay, simulated payment, duplicate payment, role access beyond the current 401, historical averages, and the full lifecycle.

Do not replace a skipped test with one that passes without asserting that behaviour.
