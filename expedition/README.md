# Luma • The Thirteenth Hour

Standalone 3D exploration prototype. The Flutter and Serverpod timed game stays separate. This version uses Three.js, WebGL 2 and a small Node.js LAN room service. No CDN, credentials or sensor permissions required.

## Start

With Node 22+ in this directory, install once with `npm ci`. Run `node server.mjs` for localhost or `node server.mjs 192.168.1.20 8811` using your own private Wi-Fi IPv4 address. Open the printed URL on each device with a current browser. Use trusted Wi-Fi with peer access. The HTTP service binds only to the selected address and filters by subnet. Do not expose it publicly.

## Explore

Use the same 3–10 character room name for up to four players. Choose different divers. Each has a unique appearance and matching controls. Swim using WASD, arrow keys or the joystick. Drag on the water to rotate the camera. Use M or Map & log to select a waypoint. Press E or Explore near a beacon to read a memory and make a decision for the whole team.

Visit any three sites to activate the Observatory. Continue exploring for more story choices or return to the center to finish. The first accepted choice at each site is shared and final. A specific combination of discoveries reveals a third ending. New expedition generates a different room code to share.

## Test

With the server running, use `node test.mjs http://192.168.1.20:8811` with your server URL to check four clients, unique roles, proximity checks and the hidden ending.

## Limits

Rooms are held in memory and expire after 15 minutes of inactivity. Players release their role after 30 seconds without updates. The server stops after two hours. Navigation follows the seabed. Scenery has no blocking collisions. Story branches are authored, with no AI service. This prototype has no spectator console or production authentication.
