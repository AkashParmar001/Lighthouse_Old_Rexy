# Torch Together multiplayer API

Use the generated Dart client in torchtogether_client. All calls below use the
same Serverpod client instance. Each browser tab has its own ticket. There is
no need for a frontend PR to run the server tests.

## Host and phone flow

| Call | Result | UI behavior |
| --- | --- | --- |
| client.room.create() | HostTicket with roomCode and hostKey | Show only the six-character roomCode in the QR link and on screen. |
| client.room.join(code, nickname) | JoinTicket with roomCode, playerKey and color | Keep the ticket for reconnects. Show the assigned color. |
| client.room.roster(code, hostKey) | List<String> | Show registered names in join order. This is not an online presence list. |
| client.room.status(code, key) | int | Use either ticket key. Zero means lobby. Positive values are seconds remaining. Expired rooms throw RoomException. |
| client.room.start(code, hostKey) | void | Enable once two players join. Disable during the call. If the response is lost, check status before retrying. |
| client.game.watchRoomTorches(code, hostKey) | Stream<TorchState> | Subscribe after start. Each event updates one light. Use color as the per-round identifier. |
| client.game.sendPlayerTorch(code, playerKey, input) | Future<void> | Open once after start and pass a Stream<TorchState>. The future completes when streaming stops. |

### Rules

- Trim and uppercase the code. The alphabet excludes I, O, 0 and 1.
- Names are trimmed, unique ignoring case, and limited to 24 UTF-16 code units.
  Reject control characters and avoid invisible formatting characters.
- The lobby expires 15 minutes after creation. A round lasts 90 seconds from
  start. Joining closes at start. The server accepts 2 to 12 players.
- Poll status once per second. Only the host needs to poll roster while waiting.
  Stop polling when leaving. Do not overlap outstanding polls.
- Send normalized x and y in the range 0 to 1, top-left origin. Color is a
  required string such as #FFB74D. The server uses the ticket color. Keep
  only the latest pointer position and send at approximately 15 Hz.
- Only one active sender per ticket. Up to three host watchers per room.
  Cancel old subscriptions before opening new ones. Reuse the original
  ticket after a network interruption. A repeat join consumes another seat.
- Streams deliver new movement only. After reconnect, resend the latest
  position. Check status on stream closure. Live positions do not persist.
- Handle RoomException separately from transport failures. Present the
  message for rejected input. Back off on throttling. Retry network errors
  with bounded delays and a manual retry option. Never log raw tickets,
  embed keys in URLs or include keys in analytics.
- This API uses temporary guest tickets. A lost ticket cannot be recovered by
  nickname. Use HTTPS and WSS outside trusted local development.

## Backend operating limits

PostgreSQL coordinates the 256 active-room limit and serializes joins and
starts per room. Expired rows are rejected on access and pruned during room
creation. Torch positions and connection budgets are process-local. Use one
server instance for this version.

Fixed-window limits per immediate network peer per process are 12 creates,
80 join attempts and 30 starts per minute, 120 combined status and roster
requests per second, and 60 stream opens per 10 seconds. Proxies can pool
users behind one address. Check limits against the actual Cloud ingress
before inviting a crowd. The server forwards at most one position per 50 ms
per player and rejects more than 120 incoming events in a clock second.

## Verification

The server test suite uses disposable PostgreSQL for concurrent endpoint
tests. The client tool check_multiplayer.dart exercises the actual server
with one host and two players. Test only against a disposable demo room.
A physical phone test still needs Wi-Fi or a reachable HTTPS deployment.


## Server-authoritative rounds

After room.start succeeds, the server owns five randomly placed clues, a
90-second deadline, and a shared team score. The game runs on one Serverpod
instance. Existing sendPlayerTorch and watchRoomTorches calls still work.

- game.hostFrames(code, hostKey) streams HostFrame snapshots roughly ten
  times per second. Each includes torches, visibleClues, timeLeftMs and score.
  A host can use this instead of the raw torch stream. The watcher cap covers
  both types of subscription together.
- game.result(code, key) returns RoundScore to the original host or a player.
  It works after the room expires. It returns only counts, points, elapsed
  durationMs, finished and won. No hidden coordinates or access keys.
- When room.status reports an expired room, read game.result with the original
  ticket. Before start there is no result. The result is tied to a room ID,
  so a reused room code cannot grant access to another team's score.

Positions are normalized. Distance scales the horizontal axis by 16/9.
One torch within 0.12 reveals a temporary glimmer. Two distinct player
tickets must each remain in range for at least 1000 ms concurrently.
Holding still on an open stream counts. Leaving or disconnecting breaks
that ticket's hold. No client timestamps, hit claims, or points are accepted.
Out-of-bounds inputs are clamped for the legacy display but cannot score.
Each discovery stays visible and earns 100 team points once, up to 500.
Visible clue IDs run from 0 to 4. Asset names clue_1 through clue_5 are
logical identifiers for the UI team.

A round ends on the last discovery or timeout. The database stores the
private layout, original ticket digests, discovered IDs and round duration.
Timeout results use the persisted deadline even when no client is connected.
After a server restart, reconnect with the same ticket and resend position.
Saved discoveries survive, but partial holds and live positions reset.
Guest tickets distinguish sessions, not physical humans. Multiple devices
or tabs controlled by one person can still cooperate. This is not ranked play.

## Lost connections

A clean disconnect releases the sender slot. Reopen sendPlayerTorch with the
same code and playerKey. After a network interruption, the previous socket
may still be alive. In that case use the following recovery sequence.

1. Stop local input to the previous stream. During an active round call
   client.game.resumePlayer(code, playerKey) once. It validates the original
   ticket, retires the old sender and returns the same JoinTicket. A host
   key, a nickname, an expired room or another room's key cannot resume it.
2. Open one fresh sendPlayerTorch stream with the returned ticket. Send the
   current position. The color and seat survive. The old hold is cleared.
3. Retry temporary network errors with backoff and jitter. Do not automatically
   take over again when another tab is already sending. A holder of the same
   ticket has the same authority. Resume is limited to 36 calls per 10 seconds
   per network peer. Do not log the ticket.

In a lobby, keep polling status with the original ticket. After expiry, use
game.result. During play, hostFrames gives a current snapshot after reconnect.
The raw watchRoomTorches stream only publishes movement, without removal
events. The server removes the light on stream closure or takeover. A silent
network failure can take longer to detect than a normal close. Serverpod's
WebSocket ping interval is five seconds. Browser-side retry and ticket
retention are the responsibility of the UI.
