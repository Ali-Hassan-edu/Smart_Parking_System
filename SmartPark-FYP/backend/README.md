# SmartPark API

Phase 1 Express scaffold.

```powershell
cd backend
npm install
npm test
npm start
```

`GET http://localhost:5000/health` returns 200. Copy `.env.example` to `.env` locally if you want a different port. Do not commit `.env`. Leave `JWT_SECRET` empty until authentication is implemented; the process still starts and still denies protected routes.

MongoDB is optional. A refused connection is logged and the port still opens.

Protected routes return 401. Public auth routes return 501. `POST /api/gateway/events` returns 400 or 501 and does not change parking state.
