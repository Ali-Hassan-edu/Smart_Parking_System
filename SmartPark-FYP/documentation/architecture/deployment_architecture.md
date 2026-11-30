# Deployment

The intended demonstration is local:

- API on port 5000.
- Flutter on an Android emulator, Chrome, or Windows.
- MongoDB on 127.0.0.1:27017 when a supervisor approves it.

There is no Kubernetes cluster, no hosted payment provider, and no production secret in the repository. `JWT_SECRET` in `.env.example` is empty.
