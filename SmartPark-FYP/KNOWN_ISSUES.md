# Known issues

These are incomplete on 2026-12-03. They are not claimed as done.

- A large number of named routes still return `PlaceholderScreen`, including separate upcoming and past booking pages, several admin analytics pages, sensor diagnostics, and layout editing. The working facility flow does not depend on those pages.
- Forgot-password mail to an outside inbox is not connected. The screen calls the reset API. That call was not executed in this pass.
- The ten-vehicle animation, the two manual registrations, and Exit selected were not operated in Chrome. The server side of generate, authorize, reject, park, pay, exit, and reset was executed.
- No two-browser timing was measured, so real-time delay is unknown.
- The phone route guard sends every administrator or operator address to the staff-web notice, including when a driver opens one. On the web, a driver is sent to the driver home. The web branch was not executed in the unit test because tests do not set `kIsWeb`.
- The older digital-twin screen can still call server functions. The yard demonstration is the `FIX-` path. Use Reset demo there, not an ad-hoc delete.
- Driver departure from the phone completes the session inside `depart_after_payment`, so the yard rarely sees a long exiting phase for that path.
- Android layout was not rechecked on a device in this pass.
- Security advisors were not re-run after the new gate functions.
