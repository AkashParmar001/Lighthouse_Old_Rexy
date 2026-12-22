# Character artist • feature/avatars

Read [shared rules](../TEAM.md). Deliver crew.json, matching GLBs and optional CREDITS.md only. Modify an existing row in place.

~~~json
{"id":"mira","name":"Mira","role":"Navigator","color":"#5affd0","quote":"The current carries voices. I know where to listen.","model":"mira.glb"}
~~~

## Enforced limits

- Preserve the ordered IDs mira, kael, lyra, orin and corresponding names. Keep the roles Navigator, Salvager, Archivist and Sentinel consistent with this build. Role ≤14 characters, quote ≤120, unique six-digit hex colors with leading #. No markup.
- Use null for a built-in body or the lowercase ID plus .glb. Maximum 3 MiB, 12,000 triangles and six primitives per model. One skin, at most 64 joints. Exactly two animation clips named Idle and Swim, case sensitive. No other clips, skins or shape keys.

## Rig and silhouette review

1. Make Mira recognizable by navigation equipment, Kael by salvage tools, Lyra by archive gear and Orin by protective plating. Use color and silhouette together. Check readability from behind. Keep viewports clear of large capes, props and particle effects.
2. Place the origin between the feet or fins. Face local +Z with head along +Y. Match the selection screen, approximately 2.5 m tall including gear, ≤1.5 m wide at rest. Keep the top below 3 m. The name tag is at 3.26 m. The engine adds the tag and selection ring.
3. Use a single stable root, a clean bind pose and consistent left/right joint names. Normalize weights, use at most four influences per vertex, remove unweighted vertices and bake constraints and IK to deform bones. Test hands, shoulders and knees at maximum flexion.
4. Animate in place at 24 or 30 fps. Suggested Idle duration 2–4 s and Swim 1–2 s. Keep root translation and rotation fixed. Match loop boundaries, avoid a duplicated pause frame, and check intermediate blends. The game supplies position, yaw, bob and speed. Do not add camera motion, global travel or gameplay triggers.
5. Test in the picker, while stationary, turning, swimming and stopping. Observe from a second device. Verify the local halo and remote tag remain visible. Check that the procedural body disappears after load. Compare with the other three divers for consistent scale. Character powers and other actions require separate engine work.
