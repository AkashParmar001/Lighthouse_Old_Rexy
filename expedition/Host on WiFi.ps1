$ErrorActionPreference='Stop'
Set-Location $PSScriptRoot
$env:LUMA_LOCAL_KEY=''
$env:EXPEDITION_SERVERPOD=''
$env:LUMA_SAVE_DIR=Join-Path $env:LOCALAPPDATA 'Luma/Nereus'
$ip=Read-Host 'Enter your laptop private Wi-Fi IPv4 address from ipconfig'
if($ip -notmatch '^(10[.]|192[.]168[.]|172[.](1[6-9]|2[0-9]|3[01])[.])' -or !([ipaddress]::TryParse($ip,[ref]$null))){throw 'Private IPv4 address required'}
Write-Host "Trusted Wi-Fi only. On this laptop open http://${ip}:18815/?case=1 or enter $ip in the Android client."
$node=if(Test-Path './node.exe'){'./node.exe'}else{'node'}
& $node server.mjs $ip 18815
