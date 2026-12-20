#!/usr/bin/env bash
# Use a separate isolated test cluster. Never restore over an existing database.
set -euo pipefail
umask 077
: "${PGHOST:?Set PGHOST explicitly to the isolated restore cluster}"
cd "${1:?Supply a trusted backup directory}"
[[ -f database.dump && -f SHA256SUMS ]]
[[ "$(sha256sum database.dump)" == "$(cat SHA256SUMS)" ]] || { echo 'Checksum mismatch' >&2; exit 1; }
target="torch_restore_$(date -u +%Y%m%d%H%M%S)_${RANDOM}_$$"
createdb -w --maintenance-db=postgres -T template0 "$target"
echo "Restore database: $target" >&2
pg_restore -w --exit-on-error --single-transaction --no-owner --no-acl --dbname="$target" database.dump
psql -Xqw -v ON_ERROR_STOP=1 -d "$target" <<'SQL' >&2
SELECT version FROM serverpod_migrations WHERE module='torchtogether';
SELECT count(*) AS rooms FROM torch_room;
SELECT count(*) AS rounds FROM torch_round;
DO $$
BEGIN
 IF NOT EXISTS (SELECT 1 FROM serverpod_migrations WHERE module='torchtogether')
 OR EXISTS (SELECT 1 FROM pg_constraint WHERE NOT convalidated AND connamespace='public'::regnamespace)
 OR EXISTS (SELECT 1 FROM pg_index WHERE NOT indisvalid)
 THEN RAISE EXCEPTION 'Restore validation failed'; END IF;
END $$;
SQL
printf '%s\n' "$target"
