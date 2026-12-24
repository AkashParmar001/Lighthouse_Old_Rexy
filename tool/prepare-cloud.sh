#!/usr/bin/env bash
# Create a standalone deployment preview only. Never provision or deploy here.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
release=$(mktemp -d "$HOME/luma-release.XXXXXXXX")
rsync -a --exclude=.dart_tool --exclude=.serverpod --exclude=build --exclude=.scloud \
  --exclude='passwords*.yaml' --exclude='*.pem' --exclude='*.key' --exclude='*.p12' \
  --exclude='*.log' --exclude='*.db*' --exclude='firebase_service_account_key.json' \
  --exclude='.env*' torchtogether_server/ "$release/"
cp pubspec.lock "$release/"
cd "$release"
sed -i '/^resolution: workspace/d' pubspec.yaml
dart pub get --offline
dart analyze lib
serverpod cloud --non-interactive deploy luma-expedition --wet-run --output="$release.zip"
python3 - "$release.zip" <<'PY'
import re,sys,zipfile
with zipfile.ZipFile(sys.argv[1]) as archive:
    names=archive.namelist()
    assert 'bin/main.dart' in names and 'web/pages/expedition.html' in names
    assert any(n.endswith('/migration.sql') for n in names)
    assert not any(re.search(r'passwords.*yaml|[.]env|[.]pem|[.]key|[.]p12|[.]gguf|firebase_service_account|node_modules/',n,re.I) for n in names)
    print('Checked preview',sys.argv[1])
PY
