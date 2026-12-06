# Deploying the backend to Coolify

The backend runs as one Docker container built from `backend/Dockerfile`. On start it runs `alembic upgrade head`, then serves the API on port 8000. The SQLite database (`/app/data`) and uploaded images (`/app/media`) must live on persistent volumes, or they are lost on every redeploy.

## 1. Create the app

1. In Coolify: **Projects → your project → + New → Resource**, then pick the GitHub repo (public repo, or private through the Coolify GitHub App).
2. Branch: the one you deploy from (e.g. `main`).
3. **Build Pack: Dockerfile**.
4. **Base Directory: `/backend`**, Dockerfile location: `/Dockerfile`.
5. **Ports Exposes: `8000`**.

## 2. Domain and HTTPS

In **Configuration → General → Domains** enter a domain with `https://`, e.g. `https://api.example.com`. Point that domain's DNS A record at the VPS IP first. Coolify's proxy gets the Let's Encrypt certificate and passes WebSockets (chat) through without extra setup.

## 3. Persistent storage

In **Configuration → Persistent Storage → + Add**, add two volumes:

| Name | Destination path |
|---|---|
| `artapp-data` | `/app/data` |
| `artapp-media` | `/app/media` |

## 4. Environment variables

Optional. Only `SESSION_TTL_HOURS` exists (default `720`, i.e. 30 days of login). Leave it out unless you want another value.

## 5. Health check

In **Configuration → Health Checks**: enable it, path `/health`, port `8000`. The endpoint returns `{"status":"ok"}`.

## 6. Deploy

Press **Deploy** and watch the logs. A good start ends with:

```
INFO:     Uvicorn running on http://0.0.0.0:8000
```

Check from your laptop: `curl https://api.example.com/health`.

Enable **Auto Deploy** (Configuration → General) to redeploy on every push to the branch. Migrations run on every start, so new ones are applied automatically.

## 7. Point the mobile app at it

Build the app with the deployed URL:

```bash
cd mobile
flutter build apk --dart-define=API_BASE_URL=https://api.example.com
```

Or put `API_BASE_URL=https://api.example.com` in `mobile/.env`. The chat switches to `wss://` by itself.

## Demo data (optional)

The seeding script (`scripts/faker.py`) and the paintings folder (~260 MB) are not in the image. Copy them into the running container and run the script there. It writes to the live database and media volumes, and does nothing if the database already has artworks.

```bash
# on your laptop, from the repo root
tar czf seed.tgz scripts/faker.py -C backend/data met_paintings
scp seed.tgz root@<vps-ip>:/tmp/
```

```bash
# on the VPS
docker ps                                 # find the app's container name
docker cp /tmp/seed.tgz e27944521c3a:/tmp/
docker exec e27944521c3a tar xzf /tmp/seed.tgz -C /tmp
docker exec -w /app -e PYTHONPATH=/app e27944521c3a python /tmp/scripts/faker.py --images-dir /tmp/met_paintings
docker exec e27944521c3a rm -rf /tmp/seed.tgz /tmp/scripts /tmp/met_paintings
```

It should print `Inserted 5 fake profiles and 100 artworks.` A `Corrupt EXIF data` warning is harmless. Every fake account has the password `password123`.

To seed again from scratch, the database must be empty: stop the app, clear both volumes, start it (migrations recreate the tables), then repeat.

## Notes

- Keep one container and one worker. Chat connections are held in process memory and SQLite allows one writer at a time, so scaling out breaks chat and can lock the database.
- Backups: copy `/app/data/app.db` and `/app/media` (the two volumes). Coolify's scheduled backups do not cover SQLite files in app volumes.
