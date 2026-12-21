# Torch Together

**One shared screen, 2–12 players, 90 seconds to find five hidden relics.**

Torch Together is a cooperative underwater treasure hunt built for the LightHouse × Serverpod **Here, Together** challenge. One player can make a relic glimmer. To collect it, a teammate must bring a second torch to the same spot and hold it there with them for one full second.

| Round length | Relics | Points per relic | Maximum team score |
| --- | --- | --- | --- |
| 90 seconds | 5 | 100 | 500 |

**What you can run today** — This repository includes the Flutter host display, the Serverpod backend, a generated Dart client and a multiplayer smoke test. The phone controller UI is still missing from this repository. To play on the shared screen, connect two or more player clients using the [player API](torchtogether_server/FRONTEND_API.md). To verify multiplayer without phones, [run the smoke test](#verify-multiplayer-without-phones).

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
