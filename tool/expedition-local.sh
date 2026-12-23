#!/usr/bin/env bash
set -euo pipefail
: "${LUMA_LOCAL_KEY:?Set a temporary shared key first}"
cd "$(dirname "$0")/.."
target="$HOME/luma-expedition-dev"
mkdir -p "$target"
rsync -a --exclude=.dart_tool --exclude=.serverpod --exclude=build --exclude=passwords.yaml pubspec.yaml pubspec.lock tool torchtogether_client torchtogether_server "$target/"
cd "$target"
dart pub get --offline --enforce-lockfile
dart tool/local_credentials.dart
cd torchtogether_server
exec serverpod runner start --no-docker --no-flutter -- --apply-migrations
