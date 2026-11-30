# API endpoints

Implemented:

- `GET /health` and `GET /api/health` return 200. `database` is `not-connected` even if a later process happens to reach MongoDB, because the health payload does not inspect a live client. Treat it as process liveness only.

Not implemented, public, HTTP 501:

- `POST /api/auth/register`
- `POST /api/auth/login`
- `POST /api/auth/forgot-password`
- `POST /api/auth/verify-otp`
- `POST /api/auth/reset-password`

Fail closed, HTTP 401:

- Every other `/api/*` module route, including simulator start and pause.

Gateway:

- `POST /api/gateway/events` returns 400 for a bad envelope and 501 for a valid one. Parking state does not change.

The OpenAPI file is [../../contracts/api/openapi.yaml](../../contracts/api/openapi.yaml). It is a skeleton, not a complete contract.
