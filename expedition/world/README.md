# World artist • feature/world-map

Read [shared rules](../TEAM.md) first. Only edit sites.json, matching GLBs and optional CREDITS.md in this folder. Preserve array order and all five fields. Replace one record in place, never append another copy.

~~~json
{"id":"bell","name":"Bell Tower","x":-42,"z":-42,"model":"bell.glb"}
~~~

| Index | Frozen ID | Starting X,Z | Visual promise |
|---|---|---|---|
| 0 | bell | -42,-42 | Warm bell with no rope |
| 1 | garden | 42,-36 | Living orange tree under glass |
| 2 | wreck | -52,20 | Broken boat and burning lantern |
| 3 | court | 37,39 | Carved hands hiding a note |
| 4 | gate | 3,-70 | Two gears |
| 5 | archives | -20,61 | Wax recording |
| 6 | observatory | 0,0 | Lever behind glass |

## Enforced limits

- Name length 1–18. Keep recognizable labels consistent with the story and NPCs. Integer X and Z from -76 through 76. Observatory stays at 0,0. Separate centers by at least 20 m and keep 12 m from all four spawns at X = -4.5, -1.5, 1.5, 4.5 and Z = 21.
- Model is null or the exact ID plus .glb. At most 4 MiB, 20,000 triangles and 10 mesh primitives per landmark. Static meshes only. No skin or animation. Follow the shared image and material rules.

## Manual checks

- Export a local landmark, never the entire world. The engine anchors its origin to the seabed at X,Z. Keep its base centered at local Y=0. Aim for radius ≤7 m and height ≤16 m. Add a short foundation skirt where sloping terrain can leave gaps.
- The replacement removes the built-in landmark and platform. The engine retains terrain, beacon, witness, radar, fish and nearby scenery. Do not duplicate these. A null model restores the built-in landmark.
- Leave a central 3 m radius clear at swimming height and a 2 m approach lane on two sides. Keep the witness at local (+1.8,+1.8) in X,Z visible. The interaction prompt appears inside 5.8 m of center. Custom GLBs replace the built-in landmark and disable its default collision shapes. The host generates half-metre collision cells from transformed GLB triangles, then serves matching footprints to all clients. Keep local X and Z within ±10 m and avoid overhead bridges above swim routes. Each occupied cell is solid from the seabed to the highest intersecting triangle. Check the exported geometry for blocked approaches and keep the south vault corridor (X −9 to 0, Z 26 to 48) clear. Keep the chest at (0,14) and turbines at (±12,21) accessible. No sealed doors, required jumps or maze walls that rely on physics.
- Approach from each compass direction, rotate the camera and check the beacon, witness and ground contact. Check the minimap label at phone width. Avoid putting crucial clues on the back of a mesh or in baked text. Test both diver and third-person camera clearance.
