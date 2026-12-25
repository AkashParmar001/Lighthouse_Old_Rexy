# Luma 3D • The Last Expedition

**LightHouse × Serverpod · Here, Together**

**1–12 divers · 12 voyage stops · 5 connected districts · 15 evidence records · 2 endings**

Ten years ago, one diver returned from Nereus. His ID card is still underwater, and his name is missing from the crew manifest. Explore the station together, compare the evidence and decide whether to broadcast the truth or flood the archive.

## Hackathon links

| Resource | What to expect |
| --- | --- |
| [Serverpod Cloud deployment](https://luma-expedition.serverpod.space/) | Project `luma-expedition`. The landing page runs a live story check. |
| [GitHub repository](https://github.com/AkashParmar001/Lighthouse_Old_Rexy) | Game, backend, tests and setup instructions |
| [Live story decision](https://luma-expedition.serverpod.space/expedition/v1/endings?state=00000000000) | A read-only example from the companion story, *The Thirteenth Hour*. The sample returns `"options":3`. |

**To play the 3D game, start a host on a laptop.** The public Cloud link demonstrates the backend. A local game works without Cloud credentials.

## Play The Last Expedition

On Windows x64, install Node.js 24 and use a WebGL 2 browser. In PowerShell, start from the repository root.

```powershell
cd expedition
npm ci --include=dev --omit=optional --ignore-scripts
```

Choose one launcher from the same folder. Keep its terminal open during play.

| Mode | PowerShell command | How to join |
| --- | --- | --- |
| Solo laptop | `& '.\Start Laptop Mode.cmd'` | Opens Edge with automatic graphics detection, a 60 FPS default target and group size 1. [Laptop mode details](expedition/README.md#windows-laptop-mode) |
| Local browser | `& '.\Start The Last Expedition.cmd'` | Open [the investigation lobby](http://127.0.0.1:18815/?case=1) and choose group size 1 for solo play. |
| Shared Wi-Fi | `& '.\Host on WiFi.ps1'` | Enter the host's private Wi-Fi IPv4 address. Open the printed address on every device and use the same room code. |

Use a trusted private network for multiplayer. LAN traffic uses plain HTTP. The [Android client](expedition/phone/) also needs the laptop host. Enter the laptop's IP address in the app.

### First dive

1. Choose **The Last Expedition**, a role and crew size. Select **Create lobby**, share the code with your crew, then **Start expedition**. Guests use **Join lobby**. For solo play select 1.
   Leela needs two answers. Find the passenger’s identity in the ferry register and explain his memories using the station records. Hold **Space** to reach Moon Pier, press **V** and choose **Use Notebook**. Follow the equipment trail through 12 stops. You can switch to the station at any time. **Story so far** explains your discoveries.
2. At **Reception** in Lantern Harbour, press **F** or tap **Torch**. Stay within five metres for three seconds. Multiplayer needs two divers with lit torches at the same site.
3. Read the record and choose the conclusion the evidence supports. A wrong answer requires another scan.
4. Open **Atlas** with **M** or tap the map. Complete the harbour, explore Glass Gardens and Tidal Library in either order, then visit Storm Relay and the Sixth Chamber.
5. After all 15 records, repair one role contact solo or two distinct contacts in co-op. The first confirmed ending applies to the whole crew.

Swim with **WASD** or the touch joystick. Drag to look around. Use **Space** to rise and **C** to dive. Ask **ECHO** for the nearest available record.

## How the game works

| Component | Responsibility |
| --- | --- |
| [Three.js and WebGL 2](expedition/game.mjs) | Underwater world, diver controls, maps and shared evidence |
| [Node.js host](expedition/server.mjs) | Validates movement, roles, torch overlap, evidence and the final decision |
| [Offline ECHO](expedition/README.md#echo-and-the-seven-witnesses) | Offers hints through built-in rules and an optional local model. Only the host needs the model. |
| [Serverpod and PostgreSQL](CLOUD-SETUP.md) | The Cloud-connected host saves and restores room checkpoints over authenticated WebSockets. Movement stays local. |

The launchers above use local saves. For a Cloud-backed session, the trusted host operator runs `bash tool/host-cloud.sh` from the repository root in Ubuntu on Windows. This launcher listens on the laptop only. See [Cloud setup](CLOUD-SETUP.md) for the private credential requirements. Keep the host key out of Git and player devices.

## Verify the build

From the `expedition` directory after installing dependencies, run these local checks.

```powershell
npm test
node tools/smoke.mjs
node tools/campaign.mjs
```

The smoke test checks multiplayer and role assignment. The campaign test drives a solo room through all 15 records and the final decision. For additional checks, see [ECHO verification](expedition/README.md#verification) and the [Ubuntu production rehearsal](CLOUD-SETUP.md).

## More in this repository

- [The Thirteenth Hour](expedition/README.md#explore) shares the 3D engine and follows a separate memory-based story.
- [Torch Together](#torch-together-timed-game) is the separate Flutter timed game described below.
- [Team workflow](expedition/TEAM.md) · [World assets](expedition/world/README.md) · [Stories](expedition/story/README.md) · [Avatars](expedition/avatars/README.md) · [Local Serverpod guide](expedition/backend/README.md)

---

## Torch Together timed game

**One shared screen, 2–12 players, 90 seconds to find five hidden relics.**

Torch Together is a cooperative underwater treasure hunt built for the LightHouse × Serverpod **Here, Together** challenge. One player can make a relic glimmer. To collect it, a teammate must bring a second torch to the same spot and hold it there with them for one full second.

| Round length | Relics | Points per relic | Maximum team score |
| --- | --- | --- | --- |
| 90 seconds | 5 | 100 | 500 |

Open the host in one browser. Players scan the lobby QR code or open `/?join=` on the same site and type the room code. Phones use touch and laptops use a mouse or trackpad. [Test on a phone hotspot](#phone-hotspot-mode) or [run the smoke test](#verify-multiplayer-without-phones).

[Quick start](#quick-start) · [Architecture](#architecture) · [Repository guide](#repository-guide) · [Deployment](#deployment)

## How a round works

1. **Open the host display.** The host creates a room and displays its six-character code. Players join with that code and a nickname. Each receives a unique torch color.
2. **Start the expedition.** Once at least two players have joined, the host selects **START EXPEDITION**. Joining closes and the server starts the countdown.
3. **Search together.** A single torch reveals a glimmer. Two distinct players must keep the relic illuminated together for one continuous second. If only one remains in range, the shared hold breaks.
4. **Check the result.** Each relic scores once. The round ends when all five are found or time runs out. The final server frame supplies the outcome, elapsed time and clue count. Replay creates a new lobby.

## Quick start

Use Linux or Ubuntu on WSL2 for the backend, with Dart 3.14.3 and Serverpod CLI 4.2.0. For the host, use a Flutter SDK that includes Dart 3.14.3 or later and a browser supported by Flutter Web. The backend workspace and Flutter app have separate dependency lockfiles.

### Start the backend

From a fresh checkout, run these commands at the repository root.

```bash
dart pub get
dart tool/local_credentials.dart
cd torchtogether_server
serverpod runner start --no-docker --no-flutter -- --apply-migrations
```

The development server uses embedded PostgreSQL. The credential helper generates local secrets once. Git ignores those files. Keep the server running for the next steps.

### Open the shared display

In a second terminal, start at the repository root.

```bash
cd client
flutter pub get
flutter run -d chrome
```

The live app opens a lobby and connects to `http://localhost:8080/` by default. If the API runs elsewhere, add `--dart-define=API_URL=https://your-api.example.com/` to the Flutter command. Include the trailing slash and use an address the browser can reach.

For visual review without a server, use `flutter run -d chrome -t lib/lobby/main.dart` for the lobby design or `flutter run -d chrome -t lib/lobby/result_preview.dart` for sample results. Both use preview data.

### Verify multiplayer without phones

With the API running on port 8080, run the following from the repository root.

```bash
dart run torchtogether_client/tool/check_multiplayer.dart
```

The script creates **its own room** with a host and two independent player connections, Amber and Blue. It checks host-only start permissions, roster order and torch delivery. It does not populate a lobby already open in Chrome.

### Run automated checks

Run each group from the repository root after installing dependencies.

```bash
# Server
(cd torchtogether_server && dart analyze && dart test)

# Flutter host
(cd client && dart analyze lib test && flutter test)
```

## Phone hotspot mode

**One laptop hosts the game. Everyone else needs only a browser.** Use a private hotspot that allows devices to communicate with each other. This mode uses HTTP and works with touch, a mouse or a trackpad. No certificate or app installation is needed for touch. For tilt controls, see [LAN motion testing](#lan-motion-test-with-three-phones).

### Set up six devices

| Device | Role |
| --- | --- |
| Laptop 1 | Run Serverpod and the LAN server. Keep the shared game screen open here. |
| Laptops 2 and 3 | Join as two players using a mouse or trackpad. |
| Phone 1 | Provide the hotspot. Join as a player if the phone can reach its connected laptops. |
| Phones 2 and 3 | Connect to the hotspot and join using touch. |

1. Turn on Phone 1’s hotspot. Connect all three laptops and both other phones to that network.
2. On Laptop 1, [start the backend](#start-the-backend) and keep it running. The LAN proxy expects the API at `[::1]:8080` on Windows. Use Node.js, PowerShell 7 and Flutter on this laptop.
3. From the repository root in Windows PowerShell, build the web client and start the hotspot server.

```powershell
Set-Location client
flutter pub get
flutter build web --no-web-resources-cdn --dart-define=LAN=true --output=build/tilt
Set-Location ..
pwsh -File tool/hotspot.ps1
```

For repeat sessions with the same build, run only the last command. If the adapter has a different name, pass its actual name with `-InterfaceAlias "Wi-Fi 2"`.

### Play a test round

Use the addresses printed by the launcher. These examples use a placeholder IP.

| Screen | Example address | Expected behavior |
| --- | --- | --- |
| Host | `http://192.168.1.20:8800/?host` | Shows a room code, QR code and empty roster |
| Players | `http://192.168.1.20:8800/` | Lists open rooms hosted by this laptop |
| Direct join | Scan the host QR code | Prefills the room code |

1. Open the host link once on Laptop 1. On the other devices, scan the QR or open the players link and select the matching room. Enter a different nickname on each device.
2. Wait for **5 / 12** on the host. Start the expedition. The room should disappear from the open list and each player should see a controller.
3. Move each torch independently. Check for five lights, then hold two on the same relic for one second. The team should earn 100 points.
4. Find all five relics or wait for the 90-second timer. Check the result and select **Play Again**. Everyone must join the new room.

### Check the LAN server without five physical players

With the launcher running, open another PowerShell terminal at the repository root. Replace the example URL with the printed players address, including its trailing slash.

```powershell
dart --packages=client/.dart_tool/package_config.json torchtogether_client/tool/check_hotspot.dart http://192.168.1.20:8800/
```

The script creates a separate room and simulates one host and five players. A successful run prints the following.

```text
Verified listing: 0
Verified listing: 5
Verified listing: closed
Received 5 distinct lights on the host.
```

This verifies the local server and streams. Open the players link on a second physical device to check hotspot reachability.

### Troubleshooting

- **Players cannot load the page.** Use the laptop’s printed address, never localhost. Check that all devices share the hotspot, client isolation is off and the laptop allows Node.js on TCP 8800 for the trusted subnet. Avoid exposing this port to the internet.
- **Only the hotspot phone cannot join.** Some phones restrict access to tethered devices. Use a router that permits peer traffic, or keep that phone as the access point and play with four controllers.
- **The page loads but no room appears.** Keep the host lobby open and in the foreground. Check that Serverpod is reachable on port 8080. Rooms disappear after start, at capacity or after 15 seconds without a successful host roster poll.
- **The laptop changed networks or the session ended.** Restart the launcher and use its new links. The listener closes after two hours. Press Ctrl+C in the launcher terminal to stop it earlier.

Open room codes and player counts are visible to anyone on the local subnet. The room list excludes names and ticket keys.

## Local Wi-Fi test

Use a trusted network. This temporary demo uses plain HTTP. The Windows host needs Node.js, a Wi-Fi IPv4 address on a private subnet and the local Serverpod API listening on IPv6 loopback port 8080. Keep the backend running. Replace the example address below with the current Wi-Fi address in both commands.

```powershell
Set-Location client
flutter pub get
flutter build web --no-web-resources-cdn --dart-define=API_URL=http://192.168.1.20:8787/
Set-Location ..
node tool/lan.cjs 192.168.1.20
```

Open the printed address on one host display. Use the QR code or the join link on the remaining devices. Each player needs a different name. Wait for the full roster before starting. Drag anywhere on the controller to aim. A new lobby needs a new code. Refreshing the host creates a different room.

The proxy accepts connections from the same subnet and closes after two hours. Stop it earlier with Ctrl+C in its terminal. If a second device cannot load the page, check that the network permits communication between clients. Do not forward this port to the internet.

## Architecture

```mermaid
flowchart TD
    H[Flutter host display] -->|Create, roster, start| R[RoomEndpoint]
    P[Player clients] -->|Join and check status| R
    P -->|Stream torch positions| G[GameEndpoint]
    G -->|Host frames and final score| H
    R --> M[RoomManager]
    G --> E[RoundRuntime and OverlapEngine]
    M -->|Membership and tickets| DB[(PostgreSQL)]
    E -->|Layout, deadline and discoveries| DB
    E --> L[In-memory torch positions and holds]
```

The generated Dart client handles room requests and real-time streams. Players send normalized coordinates from 0 to 1. The server validates input, measures overlap and calculates points. The host receives only the clues currently visible to the team, along with torch positions, remaining time and score.

| Operation | Client method | Purpose |
| --- | --- | --- |
| Create or join | `room.create`, `room.join` | Obtain a private host or player ticket |
| Manage the lobby | `room.roster`, `room.status`, `room.start` | List registered players, check time and start play |
| Move a torch | `game.sendPlayerTorch` | Stream a player's coordinates |
| Render the expedition | `game.hostFrames` | Receive the current board and final result |
| Follow movement only | `game.watchRoomTorches` | Receive individual torch updates |
| Retrieve the score | `game.result` | Read the team result without revealing hidden positions |

Share only the room code. Keep ticket keys out of URLs and logs. Reuse the original ticket after a disconnect and resend the latest position. See the [multiplayer API guide](torchtogether_server/FRONTEND_API.md) for input limits and reconnect behavior.

## Repository guide

| Path | What lives here |
| --- | --- |
| [client/lib/main.dart](client/lib/main.dart) | Live Flutter host entry point |
| [client/lib/features/host](client/lib/features/host) | Room lobby, underwater scene, torch rendering and clue collection |
| [client/lib/lobby](client/lib/lobby) | Lobby preview, result screen and result preview |
| [torchtogether_client](torchtogether_client) | Generated Serverpod client and multiplayer test tools |
| [torchtogether_server/lib/src/game](torchtogether_server/lib/src/game) | Endpoints, room management, scoring, stream limits and data models |
| [tool](tool) | Local credentials, load testing, backup and restore helpers |

## Deployment

Build the web host from `client/` with your public API base URL.

```bash
flutter build web --dart-define=API_URL=https://your-api.example.com/
```

Serve `client/build/web/` over HTTPS. Configure the browser origin in `SERVERPOD_ALLOWED_ORIGINS`, use secure WebSocket connections and store production secrets in the deployment platform.

Run **one Serverpod replica** with PostgreSQL. Live torch positions and partial holds exist in process memory, so splitting one room across replicas would break overlap detection. The configured 256-room limit is an admission guard. Measure capacity under realistic traffic before hosting an event.

Read the [operations guide](OPERATIONS.md) for migration, load testing, backup and recovery procedures.
## Luma • The Lost Minute

Select **Map & story** before starting. Pan and zoom in the journal. In play, sweep the shared board and hold two lights on each glimmer for one second. The result screen opens the recovered journal and the ending. Players can aim by dragging, or select **Enable tilt** on a trusted secure origin. Hold the phone face up for calibration, tilt gently and tap **Recenter** as needed. Dragging returns to touch.

For the local Windows test build, use PowerShell 7 and Node.js with the backend on IPv6 loopback port 8080. Substitute your Wi-Fi IPv4 address.

```powershell
Set-Location client
flutter pub get
flutter build web --no-web-resources-cdn --dart-define=LAN=true --output=build/luma
Set-Location ..
node tool/lan.cjs 192.168.1.20 luma
```

Port 8790 supports touch. Test the sensor calculations with `node tool/check-motion.cjs`.

### LAN motion test with three phones

Use a trusted private Wi-Fi network with peer communication enabled. From the repository root, with the same backend running, use PowerShell 7.2+ and your laptop’s Wi-Fi address.

```powershell
Set-Location client
flutter build web --no-web-resources-cdn --dart-define=LAN=true --output=build/tilt
Set-Location ..
pwsh -File tool/lan-https.ps1 192.168.1.20
```

1. Keep this terminal running. It prints a public certificate path and SHA-256 fingerprint. Each launch creates a new local certificate authority, signs one server certificate for the specified IP, then disposes of the signing key. Only the public root is saved. The server key is passed to Node through stdin.
2. Transfer the printed **.crt** directly from the laptop to each test phone over a trusted channel. Verify the fingerprint against the terminal before trusting it. Trusting a root affects the entire device. Use only your own test certificate and remove it after play. No trust settings are changed automatically.
3. On Android, search Settings for **Install a certificate**, select **CA certificate** and choose the file. On iPhone, install the downloaded certificate profile under **Settings → General → VPN & Device Management**, then enable the matching root under **General → About → Certificate Trust Settings**. See [Google’s certificate instructions](https://support.google.com/android/answer/2844832) and [Apple’s trust instructions](https://support.apple.com/en-us/102390).
4. Open the printed HTTP address on port 8793 on the host laptop. Its QR code sends the phones to port 8792 over HTTPS. The host traffic is unencrypted, so keep it on a trusted network. If a certificate warning appears, stop and check the IP and certificate. Never disable verification. For touch without certificate installation, use the separate port 8790 build above.
5. Join with unique names in a full mobile browser. Tap **Enable tilt**, approve motion access and hold the phone face up. Check each light before starting. **Recenter** resets neutral. Drag to return to touch.
6. Both paired listeners stop after two hours or on Ctrl+C. Remove the specific Torch Together LAN certificate or profile from each phone after testing. A new session requires a fresh certificate.
