# Luma production setup

The cloud target is the Serverpod backend. The Windows host keeps rendering, movement and offline ECHO local. No project ID, payment method, credentials or Cloud resource is created by this setup.

## Reproduce the Ubuntu checks

From the repository root with the existing Dart dependency cache and Serverpod PostgreSQL binaries installed, run `bash tool/check-production.sh`. The rehearsal uses an isolated PostgreSQL cluster on loopback port 15491, a temporary certificate and new random test secrets. It builds the native Linux bundle and runs production mode on ports 18680–18682. It checks the landing page, sample decision, database restore, rejected key and browser origin. It leaves the development database alone.

## Live deployment configuration

Confirm a Cloud project ID in the signed-in account, the exact trial expiry and that billing is unset. Stop at any cost warning. A local Dart project or deployment ZIP does not provision a Cloud project. Use a new deployment preview for the verified ID. Check the preview for private files and confirm the PostgreSQL migrations are present.

- Set SERVERPOD_ALLOWED_ORIGINS to the verified web origin, such as https://PROJECT-ID.serverpod.space with the actual ID and no trailing slash.
- Use the managed database with TLS, HTTPS public endpoints and the existing request limit. Confirm managed passwords for database, `serviceSecret`, `emailSecretHashPepper`, `jwtHmacSha512PrivateKey` and `jwtRefreshTokenHashPepper` before launch.
- Supply LUMA_CLOUD_KEY as a secret only to the server and the trusted game host. Generate 32 random bytes encoded as 64 lowercase hexadecimal characters. Without this key the private checkpoint route is disabled. Never put it into the web client, Android app, source control or deployment archive.
- For the trusted Node host set LUMA_CLOUD_PROJECT to the same verified ID and supply LUMA_CLOUD_KEY from secure storage. Leave LUMA_LOCAL_KEY and EXPEDITION_SERVERPOD unset. One trusted host handles each deployment. Serverpod stores action checkpoints and periodic saves. The laptop remains necessary to play.
- Verify the public root, /assets/assets/config.json and /expedition/v1/endings?state=00000000000 over HTTPS. Test a new disposable room and confirm restore after reconnecting the host before making any availability claim.

See [Serverpod plans and billing](https://docs.serverpod.dev/cloud/concepts/plans-and-billing) and [deployment documentation](https://docs.serverpod.dev/cloud/concepts/deployments).

## Ubuntu packaging for luma-expedition

Run `bash tool/prepare-cloud.sh` from the repository root. The output is a private staging directory under the Ubuntu home folder and an adjacent ZIP for inspection. The script only previews. The Cloud builder needs `bin/main.dart` at the package root. The workspace layout placed that file one level too deep. Use the standalone staging directory for future deployments and leave the development workspace intact.

The host credential is stored outside this repo at `~/.config/luma-expedition/cloud-host.key` in Ubuntu. Keep it private. To verify the deployed service from Ubuntu on this Windows host, use `cd expedition && node.exe tools/cloud-check.mjs < ~/.config/luma-expedition/cloud-host.key`. This creates one random QA room, verifies the Reception record, restarts the test host and checks the restored state. Do not run it against a paid environment without checking costs.


## Verified project

The deployed project is `luma-expedition`. The web endpoint is https://luma-expedition.serverpod.space/ and the API endpoint is https://luma-expedition.api.serverpod.space/. The root page checks a story decision. Rendering and ECHO still run on the Windows host.

The deployment needs these explicit settings in addition to the secret stored separately in Serverpod Cloud.

```text
SERVERPOD_ALLOWED_ORIGINS=https://luma-expedition.serverpod.space
SERVERPOD_MAX_REQUEST_SIZE=65536
SERVERPOD_DATABASE_REQUIRE_SSL=true
SERVERPOD_API_SERVER_PUBLIC_SCHEME=https
```

For a local-only web listener backed by the Cloud project, run `bash tool/host-cloud.sh` from the repository root in Ubuntu on Windows. The host uses the Node installation on Windows. Open the printed loopback address with `?case=1` appended, choose a new room and close the host with Ctrl+C. This command accesses the existing project. Check that the Starter trial remains active and billing is unset first. The original offline Laptop Mode remains separate.

Do not copy the host key to a browser, the repository or APK. The CLI lists the current trial end with `serverpod cloud project show luma-expedition`.
