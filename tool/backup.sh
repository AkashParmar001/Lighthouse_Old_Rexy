#!/usr/bin/env bash
# Supply libpq connection settings through the environment or a service file.
set -euo pipefail
umask 077
: "${PGDATABASE:?Set PGDATABASE to the source database name}"
: "${1:?Supply an absolute private backup directory outside the repository}"
[[ "$1" == /* ]] || exit 2
root=$(cd "$(dirname "$0")/.." && pwd -P)
dest=$(realpath -m -- "$1")
[[ "$dest" != "$root" && "$dest" != "$root/"* ]] || { echo 'Choose a directory outside the repository' >&2; exit 2; }
mkdir -p -- "$dest"
dir=$(mktemp -d "$dest/torch-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXXXX")
cd "$dir"
pg_dump -w -Fc --no-owner --no-acl --file=database.partial
pg_restore --list database.partial >/dev/null
mv database.partial database.dump
sha256sum database.dump > SHA256SUMS
printf '%s\n' "$dir"
