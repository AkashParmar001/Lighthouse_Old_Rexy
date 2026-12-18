# Torch Together

Serverpod 4.2.0 backend and generated Dart client for the LightHouse Here, Together challenge. The Flutter application is maintained separately.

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
