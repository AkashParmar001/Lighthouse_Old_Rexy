param(
 [string] $BindAddress = '127.0.0.1',
 [ValidateRange(1024,65535)][int] $Port = 8820,
 [switch] $Verify
)
$ErrorActionPreference='Stop'
$oldKey=$env:LUMA_LOCAL_KEY
$oldUrl=$env:EXPEDITION_SERVERPOD
$oldFlags=$env:WSLENV
$started=$false
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
 if (!(Test-Path expedition/node_modules/gltf-validator)) {throw 'Run npm ci --include=dev --omit=optional --ignore-scripts in expedition first.'}
 if (Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue) {throw "Port $Port is busy."}
 $env:LUMA_LOCAL_KEY=[guid]::NewGuid().ToString('N')
 $env:EXPEDITION_SERVERPOD='http://localhost:8082'
 $env:WSLENV="LUMA_LOCAL_KEY:$oldFlags"
 wsl.exe -- bash -lc 'bash tool/expedition-local.sh'
 if ($LASTEXITCODE) {throw 'Local Serverpod start failed.'}
 $started=$true
 Set-Location expedition
 node.exe tools/ready.mjs
 if ($LASTEXITCODE) {throw 'The authenticated local stream did not become ready.'}
 if ($Verify) {
  $checks=@('tools/check.mjs','tools/smoke.mjs','tools/recovery.mjs')
  if(Test-Path echo.gguf){$checks+='tools/echo12.mjs'}
  foreach ($file in $checks){
   node.exe $file
   if ($LASTEXITCODE) {throw "Test failed in $file"}
  }
 } else {
  node.exe server.mjs $BindAddress $Port
  if ($LASTEXITCODE) {throw 'Game host stopped unexpectedly.'}
 }
} finally {
 if ($started) {wsl.exe -- bash -lc 'cd ~/luma-expedition-dev/torchtogether_server && serverpod runner stop'}
 $env:LUMA_LOCAL_KEY=$oldKey
 $env:EXPEDITION_SERVERPOD=$oldUrl
 $env:WSLENV=$oldFlags
 Pop-Location
}
