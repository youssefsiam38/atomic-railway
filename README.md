# atomic-railway

One-container, one-volume deployment of [Atomic](https://github.com/kenforthewin/atomic) — server, web UI, and nginx bundled into a single image. Ready to ship to Railway, or run locally with `docker compose`.

## What's in the image

- `atomic-server` (from `ghcr.io/kenforthewin/atomic-server:latest`)
- Atomic web UI (from `ghcr.io/kenforthewin/atomic-web:latest`)
- nginx terminating on a single port and proxying `/api`, `/ws`, `/mcp`, `/.well-known/`, `/oauth/`, `/health` to the server; serving the SPA for everything else
- supervisord supervising both processes

Single mount: `/data` (SQLite registry + databases).

## Deploy to Railway

1. **New Project → Deploy from GitHub repo** → pick this repo. Railway reads `railway.json` for build + healthcheck.
2. **Service → Settings → Volumes → New Volume**, mount path `/data`.
3. **Service → Variables**, add:
   - `ATOMIC_SETUP_TOKEN` — paste `openssl rand -base64 24` output. Used once to claim the instance from the setup UI.
   - `PUBLIC_URL` — set to `https://${{RAILWAY_PUBLIC_DOMAIN}}` (Railway resolves the reference at deploy time). Required for OAuth / remote-MCP discovery.
4. Deploy. Open the generated `*.up.railway.app` URL and run the setup wizard.

CLI equivalent:

```bash
railway login
railway init
railway volume add --mount-path /data
railway variables set ATOMIC_SETUP_TOKEN="$(openssl rand -base64 24)"
railway variables set PUBLIC_URL='https://${{RAILWAY_PUBLIC_DOMAIN}}'
railway up
```

## Run locally

```bash
cp .env.example .env
# edit .env: set ATOMIC_SETUP_TOKEN
docker compose up -d
open http://localhost:8080
```

## Environment variables

Only two variables matter to the operator. Everything else has an opinionated default baked into the image.

| Variable | Required | Purpose |
|---|---|---|
| `ATOMIC_SETUP_TOKEN` | yes | Claims the instance on first run via the setup wizard |
| `PUBLIC_URL` | optional | Public URL of the deployment; needed only for OAuth / remote MCP |

Image defaults (do not need to be set): `ATOMIC_STORAGE=sqlite`, `ATOMIC_DATA_DIR=/data`, `PORT=8080`, `ATOMIC_INTERNAL_PORT=8081`.

## Upgrading

The image is rebuilt against `:latest` upstream tags on every deploy, so a redeploy on Railway (or `docker compose build --pull && docker compose up -d` locally) picks up the newest atomic release. Your `/data` volume is preserved across redeploys.
