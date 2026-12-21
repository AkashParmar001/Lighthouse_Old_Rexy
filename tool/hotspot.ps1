# Start after connecting the laptop to the phone hotspot.
param([string]$InterfaceAlias = 'Wi-Fi')
$ErrorActionPreference = 'Stop'
$addresses = @(Get-NetIPAddress -InterfaceAlias $InterfaceAlias -AddressFamily IPv4 |
    Where-Object { $_.AddressState -eq 'Preferred' -and $_.IPAddress -match '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)' })
if ($addresses.Count -ne 1) { throw 'Connect to one private hotspot or specify its interface name.' }
if (!(Test-Path "$PSScriptRoot/../client/build/tilt/main.dart.js")) { throw 'Build the LAN web client first. See README.md.' }
$ip = $addresses[0].IPAddress
Write-Host "Players: http://${ip}:8800/"
Write-Host "Host: http://${ip}:8800/?host"
node "$PSScriptRoot/lan.cjs" $ip hotspot
