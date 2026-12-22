# Luma • The Thirteenth Hour

Standalone 3D exploration prototype. The Flutter and Serverpod timed game stays separate. This version uses Three.js, WebGL 2 and a small Node.js LAN room service. No CDN, credentials or sensor permissions required.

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

Use the same 3–10 character room name for up to four players. Choose different divers. Each has a unique appearance and matching controls. Swim using WASD, arrow keys or the joystick. Drag on the water to rotate the camera. Use M or Map & log to select a waypoint. Press E or Explore near a beacon to read a memory and make a decision for the whole team.

Visit any three sites to activate the Observatory. Continue exploring for more story choices or return to the center to finish. The first accepted choice at each site is shared and final. A specific combination of discoveries reveals a third ending. New expedition generates a different room code to share.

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

Rooms are held in memory and expire after 15 minutes of inactivity. Players release their role after 30 seconds without updates. The server stops after two hours. Navigation follows the seabed. Scenery has no blocking collisions. Story branches are authored. Local inference is optional. This prototype has no spectator console or production authentication.

## ECHO and the seven witnesses

Tap ECHO during a dive. Choose a topic or type an English question at the bottom of the panel. Track the suggested beacon to follow the compass. Explore a beacon to speak with its witness. Ask about the bridge again as your crew changes the story. Narrate aloud enables automatic reading until you stop narration. Only locally installed English browser voices are used. If unavailable, read the text.

The host uses [SmolLM2 135M Instruct Q4_K_M](https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF) for topic classification. For a fresh checkout, run in PowerShell from this directory once before hosting.

```powershell
curl.exe -fL -o echo.gguf.download https://huggingface.co/bartowski/SmolLM2-135M-Instruct-GGUF/resolve/main/SmolLM2-135M-Instruct-Q4_K_M.gguf
if ((Get-FileHash echo.gguf.download).Hash -ne '2E8040CEAE7815ABE0DCB3540B9995EAA1FA0D2CA9E797D0A635AE4433C68C2D') { throw 'Model checksum mismatch' }
Move-Item echo.gguf.download echo.gguf
```

Free text travels over local HTTP to the host. Avoid sensitive details. One inference process at a time uses one CPU inference thread, exits after each question and has an eight-second timeout. No model daemon starts. Busy, missing or failed inference falls back to keyword routing. Topic buttons bypass inference entirely. The server uses room state and authored dialogue to compute the answer. No cloud API, microphone or player voice chat is involved. Stop the foreground host with Ctrl+C.
