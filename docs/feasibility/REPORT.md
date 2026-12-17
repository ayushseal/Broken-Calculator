# Realism feasibility checkpoint — 18 December 2026

**Result: real rigged/PBR assets import, animate and render in Godot 4.6.3 on this machine.
The AAA photorealistic quality gate is not met.** This is the requested initial feasibility
phase, not a completed 24-hour overhaul. The main game remains intact; the experiment is a
separate scene, excluded from shipping exports.

## Project and hardware audit

- Godot: `4.6.3.stable.official.7d41c59c4`, verified by executable and runtime logs.
- Renderer: Vulkan 1.4.323 / Forward+, verified in the actual GPU capture runs.
- GPU: Intel Iris Xe, driver `32.0.101.7085`. Windows WMI reports 2,147,479,552 adapter bytes;
  this integrated GPU uses shared system memory. That figure is not verified dedicated VRAM.
- CPU: Intel Core i5-1335U, 10 cores / 12 logical processors.
- RAM: 8,259,321,856 bytes (about 7.69 GiB physical).
- Available storage at audit: C 77.0 GiB; D 167.9 GiB; E 292.9 GiB.
- Python 3.14.6 and Pillow are available. Python's WindowsApps alias fails in the sandbox;
  the working executable is `C:/Users/Ayush/AppData/Local/Python/bin/python.exe`.
- Blender was not found on PATH or in its standard Program Files location. No Blender was
  installed. No dedicated 3D generation connector is available in this session.
- Godot GLB/glTF importing works without Blender. No export templates were found in the
  normal Godot user directory; no standalone executable export is claimed in this phase.
- The directory had no Git repository. Baseline checkpoint: `3a79653`.

Read AGENTS.md and all seven root project documents. Inspected router, asset production,
visuals/lighting, Godot 3D, animation, camera and game-feel skills. The active realism brief
now replaces the old low-poly direction in ART_DIRECTION.md and AGENTS.md.

Existing characters are primitive articulated figures. The room uses slab furniture, flat
wall/floor materials, a blank portrait and very visible square dust particles. The calculator
already has separate beveled keys and a working LCD, making it a stronger starting asset.
The parser, puzzle, dialogue, player controller, cinematics and audio code were not rewritten.

## Verified tests

| Check | Before visual work | Final integration |
|---|---:|---:|
| Gameplay suite | 457 passed, 0 failed | 457 passed, 0 failed |
| UI layout suite | 180 passed, 0 failed | 180 passed, 0 failed |
| Existing animation state suite | Not separately run initially | 30 passed, 0 failed |
| New actual imported-asset checks | Not applicable | 16 passed, 0 failed |
| Project checker | 71 files; 0 errors / warnings | 90 files; 0 errors / warnings |

The reported historical 443/128 counts were not reused. Tests were actually run.
Initial restricted execution failed to write Godot user data; the authorized run with normal
user-directory access passed. Import validation was likewise rerun with editor-cache access.
Logs are retained alongside this report. Structural tests do not establish animation artistry.

## Imported assets and visual assessment

**Human:** [Grab3D's casual adult](https://grab3d.com/models/characters/man-in-t-shirt/),
CC0, with disclosed Meshy-generated base/textures and provider Blender cleanup.
The downloaded rigged file differs from the static catalogue variant: actual inspection found
300,000 source triangles, one mesh/material, 24 skin bones, three 2048x2048 images, and walk/run
clips. Godot creates import LODs. Tests verify animation changes a bone pose, mesh-to-skeleton
binding, material maps, and metre scale (1.78m source height).

The model is visibly a textured 3D human with hands, clothing folds and hair geometry.
It is **not accepted as either named character**: no finger bones, no facial rig, insufficient
close-up facial/eye detail, unsuitable generic identity, no authored reactions, and imperfect
foot contact visible in the walk captures. Root motion/locomotion speed matching, IK, collision
integration and retargeting remain unvalidated. It plays in place in the lab, not through the
player controller. Do not infer that those production requirements are complete.

**Environment:** [Painted Wooden Chair 02](https://polyhaven.com/a/painted_wooden_chair_02),
Kirill Sannikov / Poly Haven, CC0. Actual glTF, binary geometry, diffuse, OpenGL normal and
packed AO/roughness/metal textures were downloaded and imported. It has coherent wear and
wood detail in the close-up capture. The earlier 2.3m Gothic chair was rejected after review;
its unused source is retained as an excluded experiment, not placed in the current lab.

Licences, original download metadata and character checksum are recorded in ASSET_MANIFEST.md.
The user confirmed no event restrictions and allowed licensed third-party/AI-assisted assets.
No assets were purchased. Runtime remains offline.

## Lighting experiment and measured performance

The experiment uses AgX, cool restrained ambient fill, warm direct light, SSAO and one
shadowed spotlight explicitly named `WindowBounceApproximation`. It improves surface and
contact readability, but does not represent physically simulated indirect light. No SDFGI,
SSR, volumetric fog or glow is enabled. Window architecture and baked GI still need production
work. LightmapGI is the next candidate once room geometry/UV2 are final; VoxelGI and SDFGI
were not benchmarked and are not claimed to be inferior from measurements.

Actual 1280x720 Forward+ runs, same camera, 120 warmup frames then 300 frame intervals:

| Scene | Mean FPS | Mean ms | P95 ms | Draw calls | Reported video memory |
|---|---:|---:|---:|---:|---:|
| Original game room | 61.01 | 16.39 | 19.43 | 405 | 122.3 MiB |
| Imported assets, original lighting | 80.30 | 12.45 | 17.81 | 259 | 254.1 MiB |
| Imported assets, experimental lighting | 57.98 | 17.25 | 21.31 | 295 | 302.4 MiB |

These are wall-clock presentation intervals with default vsync, not isolated GPU timings.
The imported scene hides both original characters and adds one candidate; the scenes have
different draw workloads. Background load and integrated-GPU power limits affect results.
No sustained gameplay FPS, 1080p target, two-character budget, or speed-up claim is established.
An initial sandboxed baseline without shader-cache access measured 32 FPS; it was superseded
by the matched-access baseline above. Raw JSON files contain the final measurements.

## Actual engine captures

- [Baseline room](baseline_room.png), [calculator close-up](baseline_calculator.png).
- [Imports with old lighting](imports_only_room.png), [experimental lighting](realism_room.png).
- [Character front](realism_character_front.png), [rear](realism_character_rear.png),
  [face close-up](realism_face.png), [chair close-up](realism_chair.png).

All are saved from the running Godot framebuffer, not concept images. The face shot is the
generic candidate, not Baba. Named-character interaction shots cannot yet be supplied because
the final characters and their hand interactions do not exist. Walk phases vary between stills.

## Prioritized next production plan

1. **Character gate first (4–6 hours):** obtain or author two suitable fictional clothed humans
   with facial and finger articulation; target roughly 30–70k triangles per visible character
   as an initial budget, then measure. Retopologize and correct weights/foot contact in a DCC.
   Blender availability needs resolving before this work; a large installation requires user
   approval. Existing generic candidate can continue as an excluded integration reference.
2. **One coherent room (5–6 hours):** acquire a restrained matching set of desk, sofa, shelves,
   curtains and household props; use the CC0 sourcing/import path proven here. Rebuild actual
   window openings and plausible room dimensions. Apply plaster/floor PBR materials with
   consistent scale. Replace square dust and blank portrait. Validate hero desk/sofa before
   downloading a large asset batch.
3. **Animation/controller integration (3–4 hours):** keep CharacterBody3D and its collision;
   put imported visuals behind the existing locomotion/reaction methods. Match walk speeds,
   add idle/turn/inspect/reactions, validate foot contact and calculator hand placement. Keep
   fallback scenes until all required states and interactions are verified.
4. **Lighting/calculator (3 hours):** trial baked lighting and a local reflection probe against
   this benchmark; tune shadow quality and antialiasing after profiling. Preserve all 19 key
   hit regions and parser behavior while refining casing and readable legends.
5. **Cinematics/audio/regression (remaining 3–4 hours):** reuse skippable timeline, subtitles
   and offline audio buses; add original character reactions only after rigs work. Run movement,
   focus, puzzle, pause and ending playtests; then install approved export templates and build.

These are planning allocations, not hours already spent. If the character gate cannot be met,
reduce cinematic ambition rather than advertise generic humans as the final cast.

## Achievable quality and blockers

A convincing small interior with sourced PBR props and improved mid-distance characters is a
credible target. GTA VI-level human close-ups, facial animation, hair/skin fidelity and a fully
photorealistic room are not a credible promise in the remaining one-day budget on this hardware
and current toolset. The principal blockers are production character assets/rigging and DCC
availability, not Godot's ability to import real assets. The experiment demonstrates a viable
pipeline and records the quality shortfall without replacing the playable game with poor art.

## Reproduce

Godot executable on this machine:
`C:/Users/Ayush/Downloads/Godot_v4.6.3-stable_win64.exe/Godot_v4.6.3-stable_win64_console.exe`

From the project directory, pass:

```text
--path . res://scenes/feasibility/realism_lab.tscn
```

For automated screenshots/measurements (opens a render window, then exits):

```text
--path . --script res://tests/capture_feasibility.gd -- realism
```

Replace `realism` with `baseline` or `imports_only` for comparisons. Run these sequentially;
parallel Godot processes can overwrite the shared UID cache. The lab is an animation/lighting
inspection scene, not the completed playable overhaul. Launch the project normally for the
unchanged playable game. Close the lab window to exit inspection.
