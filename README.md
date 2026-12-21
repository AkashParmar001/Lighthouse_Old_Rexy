# Torch Together

The Flutter host app, Serverpod 4.2.0 backend and generated Dart client for the LightHouse Here, Together challenge share this repository.

## Flutter host

The live entry point in `client/lib/main.dart` creates a room, polls its roster and starts an expedition with two or more players. The final server frame supplies the result screen. Replay creates a fresh lobby. The phone controller is not included in these frontend branches.

The Flutter package depends on `../torchtogether_client` and has its own lockfile. Run these checks from `client/` with a Flutter SDK that includes Dart 3.14.3 or later.

```bash
flutter pub get
flutter test
flutter build web --dart-define=API_URL=https://api.example.com/
```

Replace the example URL with the Serverpod API base URL including the trailing slash. The local default is http://localhost:8080/. The standalone lobby design and sample results live in `client/lib/lobby/main.dart` and `client/lib/lobby/result_preview.dart`. They use preview data.

## Local development

Use Linux or Ubuntu on WSL2 with Dart 3.14.3 and Serverpod CLI 4.2.0. Run these commands from the repository root in a fresh checkout.

```bash
dart pub get
dart tool/local_credentials.dart
cd torchtogether_server
dart analyze
dart test
serverpod runner start --no-docker --no-flutter -- --apply-migrations
```

The server uses embedded PostgreSQL. Local credentials are generated once and ignored by Git. Keep production secrets in Serverpod Cloud. Run one game server instance because active torch positions and holds live in memory.

## Multiplayer verification

With the API running on port 8080, run the smoke test from the repository root in another terminal.

```bash
dart run torchtogether_client/tool/check_multiplayer.dart
```

See the [API guide](torchtogether_server/FRONTEND_API.md) for host and player flows, limits, scoring and reconnect behavior.

See [operations and load testing](OPERATIONS.md) before deployment.
