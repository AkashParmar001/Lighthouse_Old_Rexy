# Serverpod bridge • stage 1

The Node host owns LAN sessions, movement, interaction distance, memory collection and ECHO. Serverpod independently evaluates ending eligibility. No database migration, deployed cloud service, account, stored checkpoint or live Serverpod movement stream is included in this stage.

## Run

1. Start the normal Serverpod backend following the [root guide](../../README.md#start-the-backend). Use the web port, normally 8082. Check the route from the host with the following command.
2. Start the 3D host from expedition after installing its dependencies.

~~~powershell
Invoke-RestMethod 'http://localhost:8082/expedition/v1/endings?state=00--0-'
$env:EXPEDITION_SERVERPOD='http://localhost:8082'
node server.mjs 127.0.0.1 8810
~~~

The probe should return version 1, the same state and 3 options. Substitute the private Wi-Fi IPv4 address for 127.0.0.1 for LAN access. Phones only contact Node. Keep the Serverpod URL on the host. If using WSL confirm the web port is reachable from Windows.

Run `node test.mjs http://127.0.0.1:8810` in a second terminal. Confirm a request to /expedition/v1/endings in Serverpod logs at the final decision. Stop Node, clear the variable with `Remove-Item Env:EXPEDITION_SERVERPOD`, then restart to return to standalone play. Restarting Node clears rooms.

## Contract

On a final choice Node sends six characters in bell, garden, wreck, court, gate, archives order. A dash means undiscovered. 0 and 1 mean first and second choices. No player names, room keys, chat or coordinates are sent. A malformed state returns -1, fewer than three memories returns 0 and valid unlocked states return 2 or 3. A version mismatch, unexpected answer, unreachable service or 2.5 s timeout pauses the decision. Restore service and retry. The first accepted final choice wins. A new memory during verification requires a retry.

## Integration test without PostgreSQL

With Node dependencies installed, run from the repository root in PowerShell. The test starts a temporary Serverpod instance and a loopback Node host, joins four divers, reaches the secret ending and stops both services.

~~~powershell
dart pub get
cd torchtogether_server
$env:RUN_EXPEDITION='1'
dart test test/expedition_test.dart -r expanded
Remove-Item Env:RUN_EXPEDITION
~~~

Without RUN_EXPEDITION the test checks the rule function and HTTP response only. The standalone smoke test from expedition is `node tools/smoke.mjs`.
