#!/usr/bin/env bash
# Ubuntu rehearsal only. No Cloud project or external database is contacted.
set -euo pipefail
cd "$(dirname "$0")/.."
expedition=$PWD/expedition
if [ "${TEST_EXPEDITION_RECOVERY:-0}" = 1 ]; then
 command -v node >/dev/null || { echo "Add Linux Node 22+ to PATH for the recovery test" >&2; exit 1; }
fi
probe=$PWD/tool/production_probe.dart
umask 077
work=$(mktemp -d /tmp/luma-check.XXXXXXXX)
readonly work
clear_rehearsal(){
  [[ "$work" =~ ^/tmp/luma-check\.[a-zA-Z0-9]{8}$ ]] && [[ -d "$work" && ! -L "$work" ]] || return 1
  python3 -c "import shutil,sys;shutil.rmtree(sys.argv[1])" "$work"
}
trap 'clear_rehearsal' EXIT
root=$work/source
mkdir "$root"
rsync -a --exclude=.dart_tool --exclude=.serverpod --exclude=build --exclude='passwords*.yaml' --exclude='*.pem' --exclude='*.key' --exclude='.env*' pubspec.yaml pubspec.lock torchtogether_client torchtogether_server "$root/"
cd "$root"
dart pub get --offline --enforce-lockfile
cd torchtogether_server
dart analyze lib test/security_test.dart
dart test test/security_test.dart test/expedition_test.dart -r expanded
dart build cli -t bin/main.dart -o "$work/build" --verbosity=error
pg=$(dirname "$(find ~/.cache/serverpod/pg-binaries -type f -name postgres -print -quit)")
export PATH="$pg:$PATH"
test -x "$pg/initdb"
export SERVERPOD_DATABASE_PASSWORD=$(openssl rand -hex 32)
echo "$SERVERPOD_DATABASE_PASSWORD" > "$work/pw"
initdb -U postgres --pwfile="$work/pw" --auth-host=scram-sha-256 --auth-local=peer --encoding=UTF8 --locale=C -D "$work/db" >/dev/null
openssl req -x509 -newkey rsa:2048 -nodes -subj /CN=localhost -days 1 -keyout "$work/db/server.key" -out "$work/db/server.crt" 2>/dev/null
pg_ctl -D "$work/db" -l "$work/pg.log" -o "-k $work -p 15491 -h 127.0.0.1 -c ssl=on" -w start
cleanup(){ if [ -n "${app:-}" ];then kill "$app" 2>/dev/null || true;fi; pg_ctl -D "$work/db" -m fast -w stop; }
trap 'cleanup; clear_rehearsal' EXIT
export SERVERPOD_DATABASE_REQUIRE_SSL=true
export SERVERPOD_DATABASE_HOST=127.0.0.1 SERVERPOD_DATABASE_NAME=postgres SERVERPOD_DATABASE_PORT=15491 SERVERPOD_DATABASE_USER=postgres SERVERPOD_DATABASE_REQUIRE_SSL=true
export SERVERPOD_API_SERVER_PORT=18680 SERVERPOD_INSIGHTS_SERVER_PORT=18681 SERVERPOD_WEB_SERVER_PORT=18682 SERVERPOD_ALLOWED_ORIGINS=https://luma-expedition.serverpod.space
export SERVERPOD_WEB_SERVER_PUBLIC_HOST=luma-expedition.serverpod.space SERVERPOD_API_SERVER_PUBLIC_HOST=luma-expedition.api.serverpod.space
export SERVERPOD_SERVICE_SECRET=$(openssl rand -hex 32) LUMA_CLOUD_KEY=$(openssl rand -hex 32)
for k in emailSecretHashPepper jwtHmacSha512PrivateKey jwtRefreshTokenHashPepper; do export "SERVERPOD_PASSWORD_$k=$(openssl rand -hex 64)";done
"$work/build/bundle/bin/main" --mode production --apply-migrations >"$work/server.log" 2>&1 &
app=$!
for n in {1..40};do
 if curl -fsS --max-time 2 'http://127.0.0.1:18682/expedition/v1/endings?state=00000000000' 2>/dev/null|grep -q '"options":3';then
 echo "Production route passed"
 curl -fsS http://127.0.0.1:18682/ |grep -q 'The Last Expedition'
 dart "$probe"
 if [ "${TEST_EXPEDITION_RECOVERY:-0}" = 1 ]; then
  (
   cd "$expedition"
   export EXPEDITION_SERVERPOD=http://127.0.0.1:18682 LUMA_LOCAL_KEY="$LUMA_CLOUD_KEY"
   unset LUMA_CLOUD_KEY LUMA_CLOUD_PROJECT
   node tools/recovery.mjs
  )
 fi
 PGPASSWORD="$SERVERPOD_DATABASE_PASSWORD" PGSSLMODE=require psql -h 127.0.0.1 -U postgres -p 15491 -Atc "select count(*) from luma_local_checkpoint; select count(*) from pg_stat_ssl where ssl=true;"
 test "$(curl -sS -o /dev/null -w '%{http_code}' -H 'Origin: https://outside.invalid' http://127.0.0.1:18680/)" = 403
 echo 'PASS untrusted browser rejected'
 exit 0
 fi
 if ! kill -0 "$app" 2>/dev/null;then break;fi
 sleep .5
done
tail -24 "$work/server.log"|cut -c1-165|sed -E 's/[0-9a-f]{32,}/[redacted]/g'
exit 1
