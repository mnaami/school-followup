#!/usr/bin/env bash
#
# Nightly logical backup of School Follow-up's database, self-contained under
# /opt/app/schoolfollowup. Run as `deploy` from deploy's crontab (flowise-api docs/DEPLOY.md,
# "schoolfollowup", follow-up: backups):
#
#   /opt/app/schoolfollowup/bin/backup.sh
#
# Produces /opt/app/schoolfollowup/backups/schoolfollowup-YYYY-MM-DD.sql.gz, keeps 14 days.
# Idempotent: a second run on the same day overwrites that day's file.
#
# Why its own script: flowise's /opt/flowise/bin/backup.sh dumps the databases listed in
# APPS in flowise's .env, and School Follow-up changes nothing in /opt/flowise. This reads
# no file there either. It finds the shared Postgres container by its compose labels
# (project `flowise`, service `postgres`) and dumps as the `schoolfollowup` role, which
# owns every object in its database, over the container's local socket (the official
# postgres image trusts local connections; flowise's backup relies on the same).
#
# Same scope as flowise's backups (decision D1): the dumps stay on this host, so a lost
# host loses them too. They guard against logical failure: a bad migration, a deletion.
#
# Not yet wired to monitoring: a failed run exits non-zero (cron mail / the log file), but
# no Prometheus freshness series is published, because node-exporter's textfile directory
# is flowise's. See the follow-up in flowise-api docs/DEPLOY.md.

set -euo pipefail

readonly APP=schoolfollowup
readonly BACKUP_DIR="/opt/app/${APP}/backups"
readonly DUMP_USER="${DUMP_USER:-schoolfollowup}"
readonly RETENTION_DAYS="${RETENTION_DAYS:-14}"
STAMP="$(date -u +%F)"
readonly STAMP
readonly TARGET="${BACKUP_DIR}/${APP}-${STAMP}.sql.gz"

log() { printf '[%s] %s\n' "$(date -u +%FT%TZ)" "$*" >&2; }

main() {
  install -d -m 0700 "$BACKUP_DIR"

  local cid
  cid=$(docker ps -q \
    --filter label=com.docker.compose.project=flowise \
    --filter label=com.docker.compose.service=postgres)
  [[ -n $cid && $cid != *$'\n'* ]] || { log "ERROR: expected one running flowise postgres container, found: '${cid}'"; exit 1; }

  # Written to .partial and renamed only when the WHOLE pipeline succeeded (pipefail): a
  # pg_dump that dies halfway still yields a valid-looking gzip, and a truncated dump that
  # looks like a backup is worse than none.
  log "dumping database ${APP} as ${DUMP_USER}"
  if docker exec "$cid" pg_dump --username="$DUMP_USER" --clean --if-exists "$APP" \
       | gzip -9 > "${TARGET}.partial"; then
    mv "${TARGET}.partial" "$TARGET"
    log "wrote ${TARGET} ($(stat -c %s "$TARGET") bytes)"
  else
    rm -f "${TARGET}.partial"
    log "ERROR: backup FAILED for ${APP}"
    exit 1
  fi

  find "$BACKUP_DIR" -name "${APP}-*.sql.gz" -mtime "+${RETENTION_DAYS}" -delete
  find "$BACKUP_DIR" -name '*.partial' -mtime +1 -delete
  log "retention ${RETENTION_DAYS} days: $(find "$BACKUP_DIR" -name "${APP}-*.sql.gz" | wc -l) dump(s) kept"
}

main "$@"
