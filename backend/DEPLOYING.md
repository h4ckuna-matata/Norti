# Deploying the backend to mikr.us (Docker, 1 GB RAM)

How it works:

1. A push to the `deployment` branch that changes `backend/` runs the GitHub Action `.github/workflows/backend-image.yml`. It builds the image and pushes it to the private `ghcr.io/h4ckuna-matata/artapp-backend` with the tags `latest` and `<commit sha>`. You can also start it by hand: **Actions → Backend image → Run workflow** (pick the `deployment` branch).
2. Nothing is built on the server (1 GB RAM is not enough). The server only pulls the ready image: `docker compose pull && docker compose up -d`.
3. On start the container runs `alembic upgrade head`, then serves the API on port 8000. The SQLite database (`data/`) and uploaded images (`media/`) live in folders next to `docker-compose.yml`, so a new version does not wipe them.

## 0. What you need

- A mikr.us server with Docker: plan 2.1 or higher (Mikrus 1.0 has no Docker).
- The server number and your mikrus ID from the welcome email. SSH: `ssh root@srvXX.mikr.us -p 10<ID>`.
- A free port forwarded on IPv4, e.g. `20<ID>` or `30<ID>`. The mikr.us panel lists your ports.

## 1. Once: GHCR token

The image is private, so the server has to log in to the registry.

1. GitHub → **Settings → Developer settings → Personal access tokens → Tokens (classic) → Generate new token**. Scope: only `read:packages`. Expiry: preferably after the hackathon.
2. If the `h4ckuna-matata` organization uses SSO, click **Configure SSO → Authorize** next to the token.

## 2. Once: the first image

The workflow file must already be on `main`. Create the `deployment` branch and push it:

```bash
git checkout -b deployment main
git push -u origin deployment
```

Wait for a green build in the **Actions** tab. Then open **organization → Packages → artapp-backend → Package settings** on GitHub and check that visibility is **Private**.

## 3. Once: prepare the server

```bash
ssh root@srvXX.mikr.us -p 10<ID>

# Docker (if `docker --version` does not find it)
curl -fsSL https://get.docker.com | sh

# log in to GHCR: GitHub login + the token from step 1 as the password
docker login ghcr.io -u <your-github-login>

mkdir -p /opt/artapp && cd /opt/artapp
```

Copy two files from the `deploy/` folder on your laptop:

```bash
# on your laptop, from the repo root
scp -P 10<ID> deploy/docker-compose.yml root@srvXX.mikr.us:/opt/artapp/
scp -P 10<ID> deploy/.env.example root@srvXX.mikr.us:/opt/artapp/.env
```

On the server, set `API_PORT` in `/opt/artapp/.env` to your forwarded port, e.g. `API_PORT=20123`.

## 4. Start

```bash
cd /opt/artapp
docker compose pull
docker compose up -d
docker compose logs -f        # wait for "Uvicorn running on http://0.0.0.0:8000", then Ctrl+C
docker compose ps             # after about a minute STATUS should show "(healthy)"
curl http://localhost:<API_PORT>/health    # {"status":"ok"}
```

## 5. Domain and HTTPS

The simplest option is a free mikr.us subdomain: in the panel (or with the `domena` command on the server) add a subdomain pointing at `API_PORT`. You get an address like `srvXX-<port>.wykr.es`. The mikr.us proxy reaches the server over IPv6, and a port published by Docker listens on both IPv4 and IPv6, so nothing else needs setting up.

Check from your laptop: `curl https://<your-subdomain>/health`.

Verify on the first deploy (not confirmed in the mikr.us docs):
- that the wykr.es subdomain serves HTTPS for your port,
- that it passes WebSockets, i.e. the chat works. If not, the alternative is your own domain through Cloudflare (AAAA record to the server's IPv6, proxy on).

## 6. Mobile app

```bash
cd mobile
flutter build apk --dart-define=API_BASE_URL=https://<your-subdomain>
```

Or put `API_BASE_URL=https://<your-subdomain>` in `mobile/.env`. The chat switches to `wss://` by itself.

## Updating to a new version

Move the changes from `main` to `deployment`:

```bash
git checkout deployment && git merge --ff-only main && git push
```

After a green build in Actions, on the server:

```bash
cd /opt/artapp
docker compose pull && docker compose up -d
docker image prune -f         # removes old images; the mikrus disk is small
```

Migrations run by themselves on start.

**Rollback**: set `TAG=<sha of the previous commit>` in `.env` and run `docker compose pull && docker compose up -d` again. Migrations are not reverted, so if the new version changed the database schema, also restore a backup of `data/`.

## Backups

Everything worth keeping is in `/opt/artapp/data` and `/opt/artapp/media`:

```bash
cd /opt/artapp && tar czf /root/artapp-backup-$(date +%F).tgz data media
```

## Demo data (optional)

The seeding script `scripts/faker.py` and the paintings folder (~260 MB) are not in the Docker image.

```bash
# on your laptop, from the repo root
tar czf seed.tgz scripts/faker.py -C backend/data met_paintings
scp -P 10<ID> seed.tgz root@srvXX.mikr.us:/opt/artapp/
```

```bash
# on the server
cd /opt/artapp && mkdir seed && tar xzf seed.tgz -C seed
docker compose run --rm -v ./seed:/seed -e PYTHONPATH=/app api \
    python /seed/scripts/faker.py --images-dir /seed/met_paintings
rm -rf seed seed.tgz
```

It should print `Inserted 5 fake profiles and 100 artworks.` A `Corrupt EXIF data` warning is harmless. Every demo account has the password `password123`. The script does nothing if the database already has artworks. To seed again from scratch: `docker compose down`, empty `data/` and `media/`, `docker compose up -d`, then repeat the steps above.

## Notes

- One container, one worker. Chat connections are held in process memory and SQLite has one writer.
- Memory: the idle container uses about 80 MB. A large photo upload costs the most, because Pillow keeps several copies of the image. With the 40 MP limit (`MAX_PIXELS` in `app/services/images.py`) the peak can reach a few hundred MB. If the container gets OOM-killed (`docker compose ps` shows restarts, `dmesg | grep -i oom`), lower that limit.
- Docker logs are capped at 3 × 10 MB (set in `docker-compose.yml`).
