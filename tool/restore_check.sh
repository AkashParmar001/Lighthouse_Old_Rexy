#!/usr/bin/env bash
# Use a separate isolated test cluster. Never restore over an existing database.
set -euo pipefail
umask 077
: "${PGHOST:?Set PGHOST explicitly to the isolated restore cluster}"
cd "${1:?Supply a trusted backup directory}"
file=database.dump.gpg
if [[ ! -f "$file" && "${TORCH_LEGACY_RESTORE:-0}" == 1 ]]; then file=database.dump; fi
[[ -f "$file" && -f SHA256SUMS ]]
[[ "$(sha256sum "$file")" == "$(cat SHA256SUMS)" ]] || { echo 'Checksum mismatch' >&2; exit 1; }
read_archive() {
  if [[ "$file" == database.dump ]]; then cat "$file"; else gpg --batch --decrypt "$file"; fi
}
read_archive > /dev/null
target="torch_restore_$(date -u +%Y%m%d%H%M%S)_${RANDOM}_$$"
createdb -w --maintenance-db=postgres -T template0 "$target"
echo "Restore database: $target" >&2
read_archive | pg_restore -w --exit-on-error --single-transaction --no-owner --no-acl --dbname="$target"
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
 IF to_regclass('public.torch_clue_contributor') IS NOT NULL THEN
   IF EXISTS (SELECT 1 FROM torch_clue_contributor c
      JOIN torch_match_seat m ON m.id=c."seatId"
      JOIN torch_clue_discovery d ON d.id=c."discoveryId"
      WHERE m."roundId"<>d."roundId")
   THEN RAISE EXCEPTION 'Invalid contribution'; END IF;
 END IF;
END $$;
SQL
printf '%s\n' "$target"
