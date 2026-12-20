# Deployment files (hifz.verathic.com)

School Follow-up runs on the shared flowise host (prod-1). It shares that host's Postgres and Caddy,
but every file of its own lives in `/opt/app/schoolfollowup` on the server. These are the sources
for those files:

| Repo file | On the server | Notes |
|---|---|---|
| `deploy/compose.yaml` | `/opt/app/schoolfollowup/compose.yaml` | compose fragment, joins the `flowise` project |
| `deploy/env.example` | `/opt/app/schoolfollowup/.env` (mode 600) | names only; real values exist only on the server |
| `deploy/schoolfollowup.caddy` | `/opt/app/schoolfollowup/caddy/schoolfollowup.caddy` | the hifz.verathic.com site, imported by the host Caddyfile |
| `deploy/backup.sh` | `/opt/app/schoolfollowup/bin/backup.sh` | nightly DB dump into `/opt/app/schoolfollowup/backups` |
| `app/build/web/` | `/opt/app/schoolfollowup/web/` | Flutter web build (`tools/prepare-firebase.sh prod` first) |
| (not in git) | `/opt/app/schoolfollowup/secrets/schoolfollowup-firebase-sa.json` | owner 10001, mode 0400 |

The shared parts live in the flowise-api repo. That covers the host Caddyfile with its `import`
line and Cloudflare `trusted_proxies`, the deploy script and workflow, the Prometheus target, and the
full runbook (`docs/DEPLOY.md`, section "schoolfollowup").

Rules:
- Compare every file with the live copy before replacing it:
  `ssh deploy@169.58.74.238 'cat /opt/app/schoolfollowup/compose.yaml' | diff -u - deploy/compose.yaml`.
- Never run a bare `docker compose up` in `/opt/flowise`. Always pass the full set of files:
  `-f compose.prod.yaml -f compose.exporters.yaml -f /opt/app/schoolfollowup/compose.yaml --env-file .env --env-file /opt/app/schoolfollowup/.env`.
- Deploy the API with flowise-api's `./deploy/release.sh deploy schoolfollowup sha-<7>`.
- Privileged steps run as root by SSH key. The `deploy` user has no sudo.
