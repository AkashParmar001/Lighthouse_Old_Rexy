# Luma • local multiplayer and recovery

The integrated profile runs on a Windows x64 host with Node 24, WSL Ubuntu, rsync, Dart 3.14 and Serverpod CLI 4.2.0. It uses an isolated WSL copy under ~/luma-expedition-dev and embedded PostgreSQL. No cloud service or API key is required. Phones only need a current WebGL 2 browser on the same trusted network.

## Launch

Run these commands in PowerShell from the repository root. Install the Node dependencies once. The WSL helper expects the Dart packages in the local cache. On a fresh machine, install the SDK and CLI and run dart pub get in WSL first. See the [ECHO setup](../README.md#echo-and-the-seven-witnesses) for optional free-text inference.

~~~powershell
cd expedition
npm ci --include=dev --omit=optional --ignore-scripts
npm test
cd ..
./tool/expedition-local.ps1 -Verify
~~~

Verification starts a local runner, exercises the four-player story and six-player vacancies, then restarts temporary Node hosts twice to test PostgreSQL recovery. It stops the runner afterwards. Use one of these for an actual game.

~~~powershell
# Laptop only
./tool/expedition-local.ps1

# Or share the game on the laptop's private Wi-Fi address
$address = (Get-NetIPAddress -InterfaceAlias Wi-Fi -AddressFamily IPv4 | Select-Object -First 1).IPAddress
./tool/expedition-local.ps1 -BindAddress $address
~~~

Open the printed HTTP address including port 8820. Leave the launcher running. Ctrl+C stops the foreground host. The launcher stops its WSL runner on normal exit, including the two-hour Node limit. If a terminal is forcibly closed, run the following cleanup before relaunching.

~~~powershell
wsl.exe -- bash -lc 'cd ~/luma-expedition-dev/torchtogether_server && serverpod runner stop'
~~~

Keep ports 8080–8082 and 8090 available for local backend services. Expose only the game port to trusted peers. No router port forwarding, tunnels, public addresses or cloud deployment. If Wi-Fi changes, restart with the new address. Avoid editing the WSL copy since the launcher refreshes it from the repository.

## Six-device rehearsal

1. Use the host laptop to type a new room code and select **Watch**. This leaves all diver seats free. Use the other two laptops and three phones as five players. For six players, open a separate player tab on the host too.
2. The first player selects 5 or 6 before joining. Everyone enters the same room and chooses a role. Each player chooses one unclaimed specialty from the four diver models. Each model offers three roles. Confirm all names, including duplicate call signs, on the host.
3. Try **Auto** for an eight-second rotation, **Map** for overhead pins, a roster entry for follow mode, or **Free** with WASD and drag. On the host, press **Go live**. Other spectators choose **Host feed**. They receive camera coordinates and game state and render locally. Player controls stay independent. The feed does not record video, carry microphone audio or consume a diver seat.
4. Recover a memory. Check the new item in **Mission** and the host log. Ask the witness two questions, then refresh the player tab to verify the same call sign and bag. ECHO remembers the last topic and visit count. No raw question history is stored in checkpoints.
5. Read the relay assignments. Two divers travel to their own beacons and press their role buttons under **Mission** before the countdown expires. The first signal starts a 25-second base window. A missed window expands the next one. Other divers can support once from a recovered beacon. A solo player can restore a solo relay.
6. Mira adds distance guidance. Kael gives 20 seconds of repair time. Lyra reveals a cipher in witness dialogue. Orin provides a 45-second shield. ECHO adapts after 30, 60 and 120 seconds without a discovery and updates assignments if someone leaves.
7. Collect three memories. Visit the Observatory and play the three notes under **Mission** in discovery order. A wrong note resets the sequence. The recovered music box adds an epilogue. The relay and song are optional so the original endings stay playable.
8. Select the shared ending. A fresh code starts another story. Check mobile narration separately, as local voices depend on the device.

## Service boundaries

Node validates actions, ownership, inventory and position submissions. Serverpod maintains a live seat map per room on an authenticated WebSocket, validates seat and coordinate bounds and returns synchronized positions. Browser clients submit movement about every 110 ms. The Node host sends spectators server-sent events. The separate Serverpod ending route checks six choices before the final decision. A backend interruption pauses confirmation. Restore the same local service and retry.

The launcher generates a temporary secret for the local development route. The host does not expose it to browsers. Checkpoints use the local-only luma_local_checkpoint table and include hashed reconnect tokens, decisions, items, witness topics, mission and activity state. Movement checkpoints are roughly two seconds apart during play. Joins and actions trigger saves. Up to 64 recent rooms are restored on start. Checkpoints older than 24 hours are ignored and pruned at backend start. A seat expires after 30 seconds of inactivity. A returning tab can reclaim its profile if capacity allows. Closing the tab or clearing session storage can lose its token.

The simplified command node server.mjs runs a memory-only room without the integrated backend. Setting EXPEDITION_SERVERPOD alone enables the ending check. The full profile additionally uses LUMA_LOCAL_KEY on both services. This is a single trusted local host design. There is no production authentication, multi-host replication or cloud synchronization.

## Additional checks

With the game running, replace the example address with its printed URL. These tests use fresh rooms and do not join the live demo. Test clients on the host cannot measure radio latency or phone rendering speed.

~~~powershell
node expedition/tools/load.mjs http://127.0.0.1:8820 12
node expedition/test.mjs http://127.0.0.1:8820
~~~

## ECHO checkpoint data

With the integrated launch profile, one transaction saves each authoritative room checkpoint and six queryable JSONB projections keyed by room code. The service initializes luma_ai_player_memory, luma_ai_conversation, luma_ai_npc_memory, luma_ai_mission, luma_ai_team_state and luma_ai_event_log on startup. The projections cascade when their parent checkpoint is removed. Startup prunes stale checkpoints after 24 hours. Restore uses the snapshot, including recent questions represented by topics, the crew puzzle, NPC recall and relay assignments. Raw questions and model prompts are excluded. Player recall is excluded from public frames.

When expedition/echo.gguf exists, -Verify also runs the 12-player AI test against the authenticated local service. The model is optional for normal hosting.
