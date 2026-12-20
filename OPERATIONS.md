# Operating Torch Together

## Deployment gate

Use one Serverpod replica with PostgreSQL. Configure production and staging
through the deployment platform before starting. The checked-in origin
placeholder intentionally fails startup. Provide SERVERPOD_ALLOWED_ORIGINS as
a comma-separated list of exact HTTPS web origins without paths, wildcards or
trailing slashes. Include the actual browser app origin, not the API hostname
unless it also serves the app. Replace the example public and database hosts.
Use platform-managed secrets for database, serviceSecret, emailSecretHashPepper,
jwtHmacSha512PrivateKey and jwtRefreshTokenHashPepper. Keep Insights private.

The server checks the HTTPS public API scheme, database TLS and a 64 KiB
HTTP request maximum. Terminate TLS at the platform ingress and require WSS.
An Origin check protects browser access only. Native clients can omit it and
still require tickets. Bound WebSocket frame sizes and open connections at
ingress. Peer limits are local to this process and may group all users behind
a reverse proxy. Avoid logging request bodies, response bodies and credentials.
The Docker image runs as UID 65532 and excludes local credentials. Apply
migrations through the deployment workflow before accepting traffic.

## Repeatable load test

Use a disposable Linux checkout on a trusted machine. Start the test server
with `bash tool/load_server.sh`. It uses development mode and separate ports.
Keep those ports private. In another terminal at the root run
`dart run torchtogether_client/tool/load_local.dart`. Stop the test server
when finished. This creates three temporary rooms. Wait at least 60 seconds
between starts so join limits reset.

The driver opens 36 independent player clients and three hosts. Each player
attempts 450 positions at 67 ms intervals with one planned 15-tick pause per
room. Each host consumes both movement and full frames. One active player per
room explicitly replaces a still-open connection with a new client. The test
checks seat identity, frame disappearance and return, cleanup, score, delivery
of at least 95% per player, and a late update from every player. Latency is
measured from local input enqueue to host receipt for delivered updates only.
Missing updates include server throttling and do not measure packet loss.

### Local verification

- WSL2, development server and embedded PostgreSQL. 16,155 of 16,155 movements
  delivered, 1,077 status calls, 957 full frames, three successful takeovers.
  Median 0.793 ms, p95 2.472 ms, p99 4.519 ms, maximum 13.364 ms.
- A separate run with raw movement watchers while Docker was building delivered
  15,936 of 16,155 movements, p95 3.976 ms and maximum 401.52 ms.
- Production-mode container on an isolated Docker network connected to a
  disposable TLS-enabled PostgreSQL 16 database, applied migrations, passed
  the HTTP health check and created one room.

These are short local tests. Measure real device latency, proxy limits and
recovery on the deployed Cloud URL before a public event.

## Database upgrade and recovery

Stop writers before deploying migration 20261218200036475. Take a backup and
rehearse the migration on a restored copy first. Apply the checked-in migration
with Serverpod before starting the new backend. It moves legacy rosters into
memberships and reconstructs player seats from round tickets. Old guest identities
cannot be linked by nickname. Do not roll back the binary against the new schema.
For rollback, restore the pre-upgrade archive separately and switch the old
binary to the verified copy. Writes after the snapshot require separate replay.

Use PostgreSQL 16 tools in Ubuntu. Configure PGUSER, PGPORT and a protected
password file for each environment. With PGHOST and PGDATABASE set to the
source, run from the backend repository root.

    archive=$(bash tool/backup.sh "$HOME/.local/state/torch-backups") || exit 1
    echo "$archive"

On an isolated restore cluster, set PGHOST explicitly to its socket or host
and use a role with database creation rights. Only restore trusted archives.

    restored=$(bash tool/restore_check.sh "$archive") || exit 1
    psql -X -d "$restored" -c 'SELECT count(*) FROM torch_player'

The check verifies SHA-256, restores into a new database and checks migration
metadata, constraints and indexes. Compare game table counts and contents
against the frozen source before switching traffic. Reapply role grants and
verify login and game access. Retire test copies when finished.
Archives contain private data and are unencrypted. Schedule encrypted off-host
backups, expiry and periodic restore drills separately. Checksums detect
corruption but do not authenticate the archive.

## Player history

Signed-in players call player.stats() and player.matches() without a key.
Guests pass playerKey from a live room or retained match. To continue as a guest,
call room.joinReturning(code, nickname, previousPlayerKey) and save the fresh
ticket securely. Any valid guest ticket for that profile gives history access.
Never log tickets. A plain guest join creates a new identity.

Stats reflect completed team matches in the retention window. History returns
newest match IDs first. Pass the last matchId as before for the next page
(default 20, maximum 50). TORCH_HISTORY_DAYS defaults to 30 (1 through 365),
measured from the round deadline. Startup and hourly cleanup remove expired
rooms, old rounds, dependent seats and unreferenced profiles in bounded batches.
Backup expiry is independent of this cleanup.
