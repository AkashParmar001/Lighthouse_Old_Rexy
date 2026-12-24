#!/usr/bin/env bash
# Run from WSL on the trusted Windows laptop only.
set -euo pipefail
cd "$(dirname "$0")/../expedition"
key="$HOME/.config/luma-expedition/cloud-host.key"
test -r "$key" || { echo 'Missing the private Cloud host key.' >&2; exit 1; }
exec node.exe --input-type=module -e '
 import {readFileSync} from "node:fs";
 process.env.LUMA_CLOUD_PROJECT="luma-expedition";
 process.env.LUMA_CLOUD_KEY=readFileSync(0,"utf8").trim();
 delete process.env.LUMA_LOCAL_KEY;
 delete process.env.EXPEDITION_SERVERPOD;
 delete process.env.LUMA_SAVE_DIR;
 process.argv=[process.execPath,"server.mjs","127.0.0.1","18817"];
 await import("./server.mjs");
' < "$key"
