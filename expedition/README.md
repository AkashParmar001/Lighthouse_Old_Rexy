# Luma 3D game guide

For the hackathon campaign, start with [The Last Expedition](#the-last-expedition) or [Windows laptop mode](#windows-laptop-mode). The default lobby also offers *The Thirteenth Hour*. The exploration and memory instructions below describe that companion story.

For local Serverpod, PostgreSQL, ECHO missions and the spectator feed, follow the [integrated runbook](backend/README.md). The Flutter and Serverpod timed game stays separate. This version uses Three.js, WebGL 2 and a small Node.js LAN room service. No CDN, credentials or sensor permissions required.

## Team development

Read the [branch workflow and export checklist](TEAM.md) before editing content. See [landmarks](world/README.md), [story and NPCs](story/README.md), [avatars](avatars/README.md) and [Serverpod integration](backend/README.md). Use a current browser supporting import maps, JSON modules and WebGL 2. Run `npm test` before hosting.

## Start

From the repository root, open PowerShell on a Windows x64 laptop with Node.js 24. Install the packages once. For local AI, also follow the [model download instructions](#echo-and-the-seven-witnesses) before starting the server.

```powershell
cd expedition
npm ci --include=dev --omit=optional --ignore-scripts
Get-NetIPAddress -InterfaceAlias 'Wi-Fi' -AddressFamily IPv4
```

For a solo test run `node server.mjs` and open http://127.0.0.1:8810/. For a group, replace the example address below with the laptop's Wi-Fi IPv4 address. Use `ipconfig` if your adapter has another name.

```powershell
node server.mjs 192.168.1.20 8811
```

Connect all players to the same trusted Wi-Fi or hotspot. Open the exact printed URL in a WebGL 2 browser on each device. Only the host needs Node and the model. The HTTP server accepts clients on the selected subnet. Keep it private. If phones cannot connect, check the IP, port, hotspot peer isolation and Windows Firewall access on the private network. Restart the server if the laptop changes networks.

## Explore

Use a shared room name of 3–10 letters or digits. The first diver selects group size (1–12, default 12). Everyone picks a role. The host locks capacity while players are connected. The open counts refresh every 1.5 seconds. Clicking Begin dive claims the seat. If two people claim the last seat, the first accepted join wins.

Choose a diver and then one available specialty. Each specialty can be claimed once per room. Small groups can start immediately. After recovering a memory, open Mission and activate your skill at the assigned beacon, or support from a recovered beacon.

| Diver | First role | Second role | Third role |
| --- | --- | --- | --- |
| Mira | Navigator • distances | Scout • nearest site | Tracker • relay partner |
| Kael | Salvager • repair | Engineer • rebreather | Quartermaster • crew air |
| Lyra | Archivist • cipher | Historian • melody | Signal analyst • range |
| Orin | Sentinel • extra time | Medic • refill | Lighthouse keeper • torches |

Swim using WASD, arrow keys or the joystick. Drag on the water to rotate the camera. Use M or Map & log to select a waypoint. Press E or Explore near a beacon to read a memory and make a decision for the whole team.

Visit any three sites to activate the Observatory. Continue exploring for more story choices or return to the center to finish. The first accepted choice at each site is shared and final. A specific combination of discoveries reveals a third ending. New expedition generates a different room code to share.

## Swimming and tideworks

| Action | Laptop | Phone |
| --- | --- | --- |
| Swim or brake | WASD or arrows, release to coast | Drag or release the stick |
| Turn camera | Drag the scene | Swipe outside controls |
| Rise | Hold Space | Hold Rise |
| Dive | Hold C | Hold Dive |
| Use a nearby object | E | Tap the gold prompt |

1. Start in a fresh room. Select **Mission → Locate Salvage chest**. Follow the arrow north to the gold diamond at (0,14). The chest is about seven metres from the middle of the spawn line. If you are above it, dive until you see the prompt.
2. Recover the tide key. The finder keeps it in their inventory. Anyone in the room can now operate the turbines at (12,21) and (-12,21). Mission points to the next unpowered device. Each device changes once per room.
3. Get within four metres of a turbine and activate it. Follow the bubbles. Release movement in the stream to drift, swim across to leave it, or swim against it. The eastern current points toward Coral Court and the western one toward West Wreck.
4. Try swimming directly into a large rock, then sliding along it at an angle. Hold Rise to clear low obstacles. Dive on top to settle there. The maximum lift is five metres above the normal swimming position. The HUD displays approximate foot clearance over the seabed.
5. Check the host camera and another player for matching height, inventory and turbine motion. The full local profile saves devices and diver height with the room checkpoint.

The shared movement solver in engine/physics.mjs sweeps a circular footprint in small steps against simplified vertical solids. Water drag, acceleration and current forces run on the client. The local host checks received movement against the same geometry. It does not simulate every control input. Room broadcasts include height and device state. This is a lightweight swimming model for local play.

## The tide vault

Join a fresh room and pick Mira for a straight approach. Tap **Vault** or V to aim south. Swim forward toward the glowing blue core. Other roles can take the same route, with a small turn after grabbing the core. Tap Vault twice to aim again. The vault is optional.

| Input | Effect |
| --- | --- |
| Torch or F | Toggle the lamp. Face the lock to see its rune. The nearest three lit divers cast spotlights. |
| Grab core, Throw, Drop | Pick up the core, throw it along the direction of travel or release it for another diver. Q drops. G triggers the first visible gear action. |
| Break crate | Smash it at close range or throw the core at it. Reclaim the core after impact. |
| Power door | Bring the core within four metres of the gate with the torch lit. The gate lifts for the crew. |
| Fit air tank | Enter the passage and fit a rebreather to refill air and halve consumption. Each diver can equip one. |
| Share air | Within three metres of a buddy, transfer up to 25 percentage points, keeping 25% in reserve. |
| Rise | Refill air near the upper swim limit. At zero air, emergency ascent continues until 25% is restored. |
| Sound | Mute or enable the procedurally synthesized game effects. Speech narration is controlled separately. |

The core starts at (-4.5,27). If it lands out of reach, return there to recall it. The crate, door and station are at Z = 32, 37 and 43 on the same line. The vault remains open for everyone in that room. Players who disconnect while carrying the core release it when their seat expires.

The guide ray patrols the south reef, flees from nearby unlit divers and follows the vault route when it sees torchlight. Wildlife, particles and stereo effects are locally rendered. Shared objects, equipment, diver positions and air are synchronized through the host. The game uses simplified collision shapes, scripted aquatic behavior and a bounded swimming area.

## Test

From a second PowerShell terminal in `expedition`, substitute the running server URL.

```powershell
node test.mjs http://192.168.1.20:8811
```

Expect a PASS message. The test creates an independent room and checks four unique divers, distance restrictions, ECHO routing, NPC memory, shared choices and the secret ending.

1. Join the same room on two devices with different divers. Move one diver and check the other device's radar.
2. Tap **ECHO → Where next?** and track the suggested beacon. Check that the distance falls as you swim toward it.
3. With the optional model installed, type “What was this place like before?” and look for **Local AI**. **Field guide** means the game used its fallback. To test the model separately, run `'What was this place like before?' | node infer.mjs` and expect a topic such as `past`.
4. Select **Narrate aloud**. Listen for the dialogue and try **Stop narration**. If no voice is available, install an English voice on that device or use the text.
5. Explore a beacon and speak with its witness. Make a choice and verify it in the other player's log. Ask ECHO about the bridge again. After three memories, return to the Observatory and confirm the crew sees the same ending.

## Limits

Standalone rooms expire after 15 minutes of inactivity. The integrated host uses 24-hour PostgreSQL checkpoints. Players release their role after 30 seconds without updates. The server stops after two hours. Divers move relative to the seabed. Built-in pillars, wreck, large boulders and tide devices have collision volumes. Divers separate on contact. Decorative corals and story rings remain passable. Custom landmarks use automatically generated collision footprints. Story branches are authored. Local inference is optional. Watch mode is read-only for game decisions. Use trusted networks because rooms have no production authentication.

## ECHO and the seven witnesses

Tap ECHO during a dive. Choose a topic or type an English question at the bottom of the panel. Track the suggested beacon to follow the compass. Explore a beacon to speak with its witness. Ask about the bridge again as your crew changes the story. Narrate aloud enables automatic reading until you stop narration. Only locally installed English browser voices are used. If unavailable, read the text.

The host uses [SmolLM2 135M Instruct Q4_K_M](https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF) for topic classification. For a fresh checkout, run in PowerShell from this directory once before hosting.

```powershell
curl.exe -fL -o echo.gguf.download https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF/resolve/main/SmolLM2-135M-Instruct-Q4_K_M.gguf
if ((Get-FileHash echo.gguf.download).Hash -ne '2E8040CEAE7815ABE0DCB3540B9995EAA1FA0D2CA9E797D0A635AE4433C68C2D') { throw 'Model checksum mismatch' }
Move-Item echo.gguf.download echo.gguf
```

## Offline ECHO

With Node 24, the dependencies and the verified weights already on the Windows x64 host, double-click **Start ECHO Offline.cmd** for a single-machine demo. No installer, internet, API token or external model server is used during play. For a LAN game use the private address instructions above. All players need local network access to the host. The model stays out of Git. A new checkout needs initial provisioning or a copy of the prepared dependencies and weights for the same platform.

For restart recovery, use the [local Serverpod launcher](backend/README.md) with previously cached Dart and PostgreSQL dependencies. The standalone launcher keeps the current room in memory only.

- **My role** explains the selected ability. **Crew** recommends a partner based on assignment, complementary skills, distance and inactivity. Ask about inventory, oxygen, the vault or progress. Repeated hints become more specific.
- **Signals** gives up to three divers different beacons. Each diver requests Signals again within six metres of the assigned site. Completing the set refills the team once. The puzzle adapts to crew changes, difficulty and remaining discoveries.
- Ask a witness about the past or the lovers, then ask “Tell me more”. **Recall** summarizes recent topics without storing the question text. Each diver retains eight topics and a last topic per witness. Shared event history keeps 32 entries. Narration requires an installed local English voice.
- Local rules handle known intents first. The optional CPU worker classifies ambiguous English into four story topics. Dialogue uses authored text and current game state. It cannot invent new story facts or answer arbitrary general questions. No cloud fallback exists. Free text travels over the local network using HTTP, so avoid private information.
- One process loads the checked model on demand. It handles requests serially, with up to 24 pending questions, eight seconds per inference, a 14-second total deadline and a 128-entry hashed topic cache. Repeated simultaneous questions share inference. Failed workers cool down for five seconds. Invalid, missing, overloaded or disabled models use the field guide. Set ECHO_DISABLE_MODEL=1 to skip the model.
- Limit each player to 12 requests per ten seconds and each question to 120 characters. The host can inspect /echo-health for queue depth, worker starts, completions, cache hits and failures. Health counters contain no player text.

### Verification

From expedition run `npm test`, `npm run test:echo` and `node tools/worker-recovery.mjs`. The last two require verified local weights. The 12-player test uses a loopback-only Node TCP guard on the host, model worker and clients and runs both fallback and model modes. The worker recovery drill intentionally interrupts only its own test process. For a full rehearsal disconnect internet while retaining the LAN, join from physical devices, check local narration and verify all role assignments.

## Crew lobby

Choose a crew capacity from 1 to 12, select a role, then **Create lobby**. Share the seven-character code with players connected to the same host. They enter the code, choose an available role and select **Join lobby**. The host starts the expedition. Select one seat to play solo. Larger investigations need two divers for paired torch scans. Waiting rooms are temporary until departure.

ECHO opens the story with recorded dialogue and captions. Skip the briefing with Escape. Sound toggles the guide along with the game audio. Ask ECHO for a voyage hint or nearby station evidence. The guide audio is bundled locally.

## World voyage

Choose **The Last Expedition → World voyage**. In new Last Expedition lobbies, both trails lead to the same final transmission. Recover the ferry register across 12 stops and verify 15 records in any order the open routes allow. Existing saves retain their original ending rules. The crew shares the route, bell reserve and recovered equipment. Each diver has a separate air meter and position.

1. Hold **Space** to rise. At the surface the diver refills and the helm opens. Use **W/S** for throttle and **A/D** to turn locally. Press **V** to inspect the current stop or choose a connected destination. Travel between stops uses the chart.
2. At Moon Pier, use the notebook. Solve the tide clerk’s riddle to unlock the compass. Visit both Gull Light and Salt Flats before heading out. The equipment hints point to the next useful stop.
3. At a submerged site, hold **C** to descend and **W** to approach the gold beacon. Open **V** within five metres. Choose a tool and read its measurement before answering.
4. Hold **Space** to return to the bell. A wrong submerged answer costs five bell units. The route keeps ten in reserve. Recall the bell to Moon Pier if needed. These are game mechanics.
5. Open **M** to review the original districts. Use **World voyage** in the Atlas to pick up the shared route again.

## The Last Expedition

**Windows**. Extract the complete portable ZIP and double-click `Start The Last Expedition.cmd`. Open [the lobby](http://127.0.0.1:18815/?case=1) in a WebGL 2 browser. For a source checkout use Node 24, install the pinned dependencies and follow the model instructions above. Start with Graphics · Light on a low-power device. Stop the host with Ctrl+C.

**Android and LAN**. On a trusted private network, run `& '.\Host on WiFi.ps1'` in PowerShell instead of the local launcher. Enter the laptop Wi-Fi IPv4 address shown by `ipconfig`. All players can use the printed URL. The Android test APK is a WebView client. Enter the same IPv4 address without the port. It needs a current Android System WebView, WebGL 2 and a running laptop host. Local HTTP traffic is unencrypted. Avoid public networks and port forwarding. Use a new room code for each session and a separate browser or device for each diver.

**Play**. Select size 1 for solo or 2–12 for co-op. Choose different roles. Swim with WASD or the touch joystick, drag to look, and use Space/C to surface/dive. Press F or tap Torch. Keep one torch in solo or two in multiplayer within five metres of a marker for three seconds. Read the evidence and choose the supported conclusion. A mistake requires another scan. Surface to replenish air. ECHO suggests the closest available record. Narration uses an installed local English voice where supported.

**Campaign route**

1. Find Reception in Lantern Harbour, then the personnel archive and power plant. Open Atlas with M or tap the map. Select a record to track it.
2. Visit Glass Gardens and Tidal Library in either order. You can split into pairs. Travel from a buoy or verified record via Atlas. Complete each district and salvage its artifact to uncover the hidden conduit.
3. Connect both branches at Storm Relay, then enter the Sixth Chamber. Collect all five artifacts for Deep Collector.
4. After the fifteenth record, repair one role contact solo or two distinct roles together. The first confirmed decision is final for the room. A new case lets you try the other ending.

**Recovery**. Both Windows launchers save standalone investigation rooms under `%LOCALAPPDATA%\Luma\Nereus`. Reopen the same host address and reload the same tab to resume your seat. The host reloads snapshots written within 24 hours. Older files stay on disk. Raw Node sessions without LUMA_SAVE_DIR are in memory. The separate Serverpod launcher uses PostgreSQL. Saves include role history and hashed seat tokens. Keep them private.

**Testing**. Run `npm test`, `node tools/smoke.mjs`, `node tools/campaign.mjs` and `node tools/echo12.mjs`. The campaign pilot drives a real solo room with collision-aware movement. From the repository root, `./tool/expedition-local.ps1 -Verify` checks the optional Ubuntu integration.

**Android build**. Set JAVA_HOME to JDK 17 and ANDROID_HOME to the Android SDK with platform android-37.0 and build tools 36.0.0. Run `./phone/build.ps1 -Output C:\Builds\Luma.apk` with an existing private output folder outside the repo. The script creates a development signing key beside the APK for local testing only. Use a separate protected release key for store distribution.

**Demo walkthrough**. Start with the harbour chart, light a torch at Reception, show the shared evidence board and ask ECHO for the next clue. Demonstrate the two branch routes on Atlas. The illustrated introduction and chart are skippable. The first scan takes three seconds. The optional model and dependencies stay on the laptop.

## Windows laptop mode

Open **Start Laptop Mode.cmd** in the extracted game folder. This starts an isolated Microsoft Edge profile and a loopback-only host using a free TCP port. Edge selects the available WebGL 2 renderer automatically. To force software rendering, run `node tools/laptop.mjs --cpu` from expedition. Choose Battery Saver (30), Balanced (default 60), Performance (90), Ultra (120) or Uncapped in the lobby. Targets depend on hardware and display refresh. The readout shows the detected renderer, measured FPS and dynamic resolution as a percentage of the quality preset. Unidentified devices show WebGL.

Start with **SOLO** and group size 1. Press **Begin dive**, close the briefing, then press **F** near Reception. Wait three seconds, read the card and choose the supporting records. Use **M** for routes. Close the game window to stop hosting. Laptop save files are stored separately under `%LOCALAPPDATA%\Luma\LaptopSaves`. A new launch uses a fresh port, so rejoin with the same room code. An abandoned seat may take 30 seconds to expire.

The game runs without a soundtrack when the optional 50-second Sound export is absent. Existing effects have their own built-in playback. The sound toggle mutes both.

### ECHO and Cloud recovery

ECHO decodes the bundled recording once and plays the section for the current event. The first underwater approach explains the beacon once per room in a browser tab. Low-air reminders can return after a refill.

The laptop host keeps the live room in memory during brief Cloud interruptions. It reconnects automatically and retries complete checkpoints, without issuing the player's action again. While **Cloud save pending** is visible, keep the host running. Changes still in memory can be lost if the process stops before the server acknowledges a save.

Run the local connection tests with `node --test tools/transport.test.mjs`. To exercise a dropped connection against the existing Cloud project, run `node.exe tools/cloud-check.mjs --drop-stream < ~/.config/luma-expedition/cloud-host.key` in Ubuntu from the expedition directory. This creates a disposable room, interrupts only its test host, and checks the restored evidence and conversation count after restart.
