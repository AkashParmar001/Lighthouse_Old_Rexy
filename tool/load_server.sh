#!/usr/bin/env bash
# Run in an isolated local checkout. The driver only connects to loopback.
set -euo pipefail
cd "$(dirname "$0")/.."
umask 077
dart pub get --enforce-lockfile
dart tool/local_credentials.dart
cd torchtogether_server
export SERVERPOD_DATABASE_PORT=18090 SERVERPOD_API_SERVER_PORT=18080
export SERVERPOD_WEB_SERVER_PORT=18082 SERVERPOD_INSIGHTS_SERVER_PORT=18081
export SERVERPOD_DATABASE_DATA_PATH=.serverpod/load/pgdata
export SERVERPOD_MAX_REQUEST_SIZE=65536 SERVERPOD_ALLOWED_ORIGINS=https://demo.invalid
exec dart run bin/main.dart --apply-migrations
