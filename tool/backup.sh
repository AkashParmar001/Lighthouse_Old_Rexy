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
recipient=${TORCH_BACKUP_RECIPIENT:?Supply the full verified GPG encryption fingerprint}
[[ "$recipient" =~ ^[A-Fa-f0-9]{40}$ ]] || exit 2
pg_dump -w -Fc --no-owner --no-acl | gpg --batch --no-auto-key-locate --trust-model always --encrypt --recipient "$recipient" --output database.partial
mv database.partial database.dump.gpg
sha256sum database.dump.gpg > SHA256SUMS
printf '%s\n' "$dir"
