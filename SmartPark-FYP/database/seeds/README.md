# Seeds

`scripts/seed_database.ps1` does not connect to MongoDB and does not insert fixtures. `backend/src/seeds/seed.js` throws if it is called.

Fixtures live in [../fixtures](../fixtures). Emails use the `.test` domain and the shared password string is a marker, not a credential that should be reused outside this laptop.
