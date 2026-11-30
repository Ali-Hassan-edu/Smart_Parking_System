# Backend architecture

`backend` is one Express process, ES modules.

- `src/modules` is one folder per business area. Routes other than public auth use `authenticate` and `authorize`, and both deny the request.
- Public auth handlers return 501.
- `src/gateway` validates the event envelope and does not apply it.
- `src/simulator` can describe scenarios. Routes are behind the same deny middleware. The clock can advance in unit tests and does not change parking state.
- `src/jobs` lists disabled jobs. `startJobs` throws if any job is enabled.
- `src/realtime` rejects sockets.

Do not add a success response for an operation that is not implemented.
