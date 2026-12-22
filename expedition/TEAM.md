# Luma production guide • contract 1

The three content branches start at the same commit as **feature/ai-backend**. Open pull requests into **feature/ai-backend**. The integrator tests the combined build before opening a release PR to main. These are team conventions. GitHub permissions do not enforce folder ownership.

| Owner | Remote branch | Only edit under expedition | First delivery |
| --- | --- | --- | --- |
| World | feature/world-map | [world/](world/README.md) | Bell Tower replacement |
| Writer | feature/story-engine | [story/](story/README.md) | Bell memory, clue and two responses |
| Character artist | feature/avatars | [avatars/](avatars/README.md) | Mira with Idle and Swim |
| Integrator | feature/ai-backend | engine, backend, tools, server, contracts | Review one complete playable encounter |

## Work from a clean checkout

Use Git, Windows x64 and Node 24 on a development machine. A player joining from a phone needs only a current WebGL 2 browser with import maps and JSON module support. No model or Dart installation is required for content work. Use the exact branch assigned above in place of feature/world-map.

~~~powershell
git clone --branch feature/world-map https://github.com/AkashParmar001/Lighthouse_Old_Rexy.git
cd Lighthouse_Old_Rexy
git status -sb
cd expedition
npm ci --include=dev --omit=optional --ignore-scripts
npm test
node server.mjs
~~~

Existing checkout with clean status? Run `git fetch origin`, `git switch feature/world-map`, then `git pull --ff-only` from the root. Never force-push, delete a teammate's work, edit generated Dart, or change dependencies on a content branch. Merge the integration branch into yours only after reviewing its changes. Ask the integrator to resolve contract conflicts.

## Release checks for every submission

1. Start with one replacement. Keep existing JSON keys, ordered IDs, case and UTF-8 encoding. Use double quotes, no comments, no trailing commas, no duplicated keys. Use JSON null for built-in geometry.
2. Keep the branch limited to your folder. Do not commit caches, editor backups, node_modules, credentials, AI weights, recordings, vendor archives or Blender source. Keep editable originals in shared team storage. Provide a source reference, author, license, modifications and attribution in CREDITS.md in your folder. Use only original or appropriately licensed content.
3. Run `npm test` from expedition. It checks manifests, named GLBs, malformed examples and all 729 local story states. Startup also validates content. npm run check validates just your current files. A failure blocks startup. Fix the export or revert the affected reference to null AND move its GLB outside the folder.
4. Restart the server after every edit. Refresh both browsers. Open http://127.0.0.1:8810/ and join a fresh room with two different divers. Check selection, movement, map, ECHO, witness, decision, shared journal and final choice. Inspect the browser console and Network tab for errors, missing models or textures.
5. From another terminal in expedition run `node test.mjs http://127.0.0.1:8810`. Also follow the [LAN instructions](README.md#start) for phone testing. Check portrait, landscape, small text, touch and frame rate on the slowest phone. Aim for 30 fps or better. Record device, browser, approximate FPS and any untested cases.
6. Run `git diff --check`. Stage only assigned files, e.g. `git add world/sites.json world/bell.glb world/CREDITS.md`. Inspect `git diff --cached --stat`, commit and use `git push origin HEAD`. Open a PR with the assigned base, changed IDs, source credits, screenshots, test output and limitations. Include GLB sizes and geometry counts for models. Wait for integration review before expanding beyond the first delivery.

## Shared GLB export rules

These are project budgets for this build. Automated checks cover file structure and selected limits. Artists must manually verify appearance, transformations, animations, licenses and performance.

- Use binary glTF 2.0, one scene, one root, one internal buffer, no external URLs or files. Place the lowercase file beside its manifest. The model value is the exact basename, without directories. No unreferenced models or subdirectories.
- Use metres, right-handed glTF coordinates, +Y up, +X east, -Z north. In Blender set metric scale 1, export with +Y up and inspect the exported axes. Apply rotation and scale before rigging. Keep the root at zero translation, identity rotation and scale 1. Never apply transforms to a finished animated armature without rebaking and checking the skin.
- Select only the intended collection. Remove hidden meshes, cameras, lights, helpers, unused actions and duplicate geometry. Check face orientation, seams, UVs, smoothing, normals and clipping. Export triangles with normals. Avoid negative scale, coplanar faces, isolated vertices and degenerate triangles.
- Use core metallic-roughness materials. Bake procedural nodes into embedded PNG or JPEG. Maximum four images per GLB, each at most 1024 × 1024. Prefer a 512 atlas. Use sRGB for color and emission, linear data for roughness, metallic and normals. Use opaque surfaces or alpha mask. Avoid large transparent layers, double-sided surfaces and bright emission that obscures beacons.
- No glTF extensions, Draco, Meshopt, KTX2, WebP, morph targets, embedded audio, executable logic, custom shaders or separate texture downloads. Check the exported GLB offline. Keep total downloaded assets small because this version loads all assigned models at startup.
- Never change IDs to fix an export. New regions, abilities, dependencies, collision data, clip names, quest types and ending rules require an integrator change first. Coordinate story references with both artists in the PR.
