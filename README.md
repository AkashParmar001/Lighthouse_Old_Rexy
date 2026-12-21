# Torch Together

**One shared screen, 2–12 players, 90 seconds to find five hidden relics.**

Torch Together is a cooperative underwater treasure hunt built for the LightHouse × Serverpod **Here, Together** challenge. One player can make a relic glimmer. To collect it, a teammate must bring a second torch to the same spot and hold it there with them for one full second.

| Round length | Relics | Points per relic | Maximum team score |
| --- | --- | --- | --- |
| 90 seconds | 5 | 100 | 500 |

Open the host in one browser. Players scan the lobby QR code or open `/?join=` on the same site and type the room code. Phones use touch and laptops use a mouse or trackpad. [Set up a Wi-Fi test](#local-wi-fi-test) or [run the smoke test](#verify-multiplayer-without-phones).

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

## Local Wi-Fi test

Use a trusted network. This temporary demo uses plain HTTP. The Windows host needs Node.js, a Wi-Fi IPv4 address on a /24 subnet and the local Serverpod API listening on IPv6 loopback port 8080. Keep the backend running. Replace the example address below with the current Wi-Fi address in both commands.

```powershell
Set-Location client
flutter pub get
flutter build web --no-web-resources-cdn --dart-define=API_URL=http://192.168.1.20:8787/
Set-Location ..
node tool/lan.cjs 192.168.1.20
```

Open the printed address on one host display. Use the QR code or the join link on the remaining devices. Each player needs a different name. Wait for the full roster before starting. Drag anywhere on the controller to aim. A new lobby needs a new code. Refreshing the host creates a different room.

The proxy accepts connections from the same /24 and closes after two hours. Stop it earlier with Ctrl+C in its terminal. If a second device cannot load the page, check that the network permits communication between clients. Do not forward this port to the internet.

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

## Phone hotspot mode

Turn on one phone’s hotspot and connect the host laptop and remaining players to it. Leave the phone providing Wi-Fi in hotspot mode. Its browser can also play if the device permits connections to tethered clients. Use a trusted network that allows peer traffic. This mode uses local HTTP for touch or mouse aiming. It does not grant motion access.

With the development backend running on IPv6 loopback port 8080, build once from the repository root and launch on the laptop.

```powershell
Set-Location client
flutter pub get
flutter build web --no-web-resources-cdn --dart-define=LAN=true --output=build/tilt
Set-Location ..
pwsh -File tool/hotspot.ps1
```

The script prints the current Wi-Fi address. Open the host link on the laptop. Players scan the room QR or open the players link in a current browser. The list shows only lobbies hosted through that laptop’s port 8800. Anyone on the subnet can see open codes and counts. Host polls refresh the listing. Full rooms, started games and rooms idle for more than 15 seconds disappear. A new hotspot can change the laptop address, so restart the script after switching networks. The listener stops after two hours.

To check room discovery and five simulated players, run `dart run torchtogether_client/tool/check_hotspot.dart http://192.168.1.20:8800/` with the actual players link.
