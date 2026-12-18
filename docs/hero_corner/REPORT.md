# Playable desk/window corner — 18 December 2026

The actual living-room gameplay now includes a licensed wooden desk and painted chair,
textured tile floor, subtle cream plaster, an open framed/grilled window, pleated mustard
curtains and a small notebook. The calculator remains readable and uses its original puzzle
engine, collision keys and HUD. This is a partial visual upgrade, not AAA or photorealistic art.

## Play and recover

Open `project.godot` in Godot 4.6.3 and run normally. The upgrade is active in the living room.
For a direct test: `godot --path . --script res://tests/manual_corner.gd`.
For the original room/player: `godot --path . -- legacy_visuals`.
The separate `scenes/feasibility/realism_lab.tscn` disables the upgrade and remains available.
Baseline art is also preserved in Git `3a79653`; previous feasibility checkpoint is `21516d1`.
No runtime network service, dynamic evaluation, or puzzle-engine replacement was introduced.

## What changed

- Kept the player capsule, controller, orbit camera, signals, calculator and challenge system.
  A visual wrapper connects their existing locomotion/reaction calls to the imported candidate.
- Candidate is about 1.78m tall, faces travel direction, and uses its supplied walk/run loops.
  Hero movement uses 1.6m/s walking and 3.8m/s sprinting to reduce animation mismatch; legacy
  mode retains the original 4.2/6.5m/s. This is deliberate speed tuning, not a controller rewrite.
- There is no authored idle or reaction clip: a neutral pose retains the walk clip's arm pose.
  There is no foot IK or retargeting. Sliding and imperfect foot contact are still visible.
- Inspected the imported mesh through RenderingServer: 166,954 vertices, 300,000 base triangles,
  eight generated LODs: 150,000 / 75,000 / 37,500 / 18,750 / 9,374 / 4,686 / 2,342 / 1,170.
  Instance LOD bias is 0.5; these counts do not prove which LOD every rendered frame selected.
  The candidate is generic, AI-assisted, and lacks facial/finger articulation; it is not final Heir/Baba art.
- Moved desk and focus camera together; retained calculator/note interaction nodes and original
  desk collision. Added simple chair collision. The window keeps the original solid wall collision.
- AgX, warm sun, cool ambient fill, restrained SSAO and one unshadowed bounce approximation.
  No SDFGI, LightmapGI, SSR, volumetrics or bloom was added. Square ambient dust is disabled.
- Manual playtesting found a stale solved instruction after restart. The room now restores the
  calculator instruction on restart and clears it on leaving; covered by integration assertions.

## Actual screenshots

All images below are real 1280×720 Godot framebuffer captures, not generated concepts.

| View | Evidence |
|---|---|
| Normal third person | [hero_third_person.png](hero_third_person.png) |
| Calculator interaction | [hero_calculator.png](hero_calculator.png) |
| Desk/window detail (inspection camera) | [hero_corner.png](hero_corner.png) |
| Walking | [hero_walking.png](hero_walking.png) |
| Near calculator | [hero_near_calculator.png](hero_near_calculator.png) |
| Matching legacy gameplay | [legacy_third_person.png](legacy_third_person.png) |

The inspection camera is not the normal gameplay camera. Baba obstructs part of that close
view; the normal and calculator views show the usable area more clearly.

## Measured gameplay performance

Rechecked: Godot 4.6.3 official, Vulkan Forward+, Intel Iris Xe driver 32.0.101.7085,
Intel i5-1335U, 8,259,321,856 bytes physical RAM (~7.69GiB). Blender was not found on PATH
or in the standard installation directory. No large tools were installed.

`tests/playable_corner_capture.gd` runs the actual room/controller at 1280×720, VSync enabled.
After 3s warmup it performs three approach → E focus → wrong calculator attempt → Escape
exit → walk back → sprint sideways loops. Both variants use the same 1.6/3.8m/s speeds for
the comparison; legacy default gameplay is faster. Frame times use monotonic wall-clock
samples. Screenshot readbacks are excluded from frame samples but included in route elapsed
time; the repeat has no screenshots. Windows debug runtime, not a standalone release build.

| Run | Duration | Frames | Mean FPS | Mean ms | p95 ms | p99 ms |
|---|---:|---:|---:|---:|---:|---:|
| Legacy | 28.03s | 1,672 | 60.49 | 16.53 | 18.31 | 19.76 |
| Hero | 28.98s | 1,671 | 60.34 | 16.57 | 19.02 | 22.91 |
| Hero repeat, final code | 28.23s | 1,694 | 59.99 | 16.67 | 18.80 | 20.67 |

Raw results: `legacy_performance.json`, `hero_performance.json`, `hero2_performance.json`.
Final sampled draw calls: legacy 422, hero 482. Godot-reported video memory approximately
204MiB legacy and 228–237MiB hero; this is not total process/system RAM or dedicated VRAM.
Both variants are near the VSync ceiling. These short runs support playable 720p performance
on this route; they do not establish GPU headroom, long-session thermals, all-stage performance,
or release-build performance. No expensive GI was enabled to obtain the result.

One earlier repeat failed the E-focus assertion (`hero-runtime2.log`); it is retained and
excluded from timings. The later final-code repeat completed all three laps. Its cause was
not conclusively isolated. An earlier minimized run was also discarded; the harness now
detects minimized measurement frames and fails rather than reporting a valid benchmark.

## Verification

After the final GDScript changes:

- Project checker: 112 files, 0 errors, 0 warnings.
- Headless import completed, exit 0; `final-import.log`.
- Gameplay: **457 passed, 0 failed**.
- UI layout: **184 passed, 0 failed**.
- Existing animation states: **30 passed, 0 failed**.
- Imported assets: **16 passed, 0 failed**.
- New room integration: **25 passed, 0 failed**, covering hero/fallback, floor contact,
  controller-driven walk/run/idle, RMB orbit handler, E focus, solution, restart, camera return,
  pause and resume. Imported LOD data also printed. Headless logs named after each test.
- Shader resource checks: **3 passed, 0 failed**; the GPU gameplay runs also rendered the shader.
- Resource-pack export succeeded (31,493,820 bytes). Headless smoke run from outside the source
  directory loaded the living room with `HERO_CORNER_READY` and `SCENE_READY`, exit 0 and no
  errors. Logs: `pack-export.log`, `pack-smoke.log`. The pack requires Godot to run; it is not
  a standalone executable and has not received a separate packaged GPU/manual playthrough.

Manual mouse UI check: clicked physical 7 ÷ 1 = and observed result 18 / score 100, restarted,
used Hint (2→1), and clicked Leave Desk to return to the gameplay camera. Restart's stale
instruction was fixed afterwards and verified by the integration suite. Native automation key
presses did not affect Godot despite focus retries; manual movement, RMB orbit, E focus and
pause are therefore **not claimed complete**. Those paths were exercised automatically instead.
The manual launcher supports `-- focus` for mouse-only checks without changing saved progress.

## Remaining work and delivery blocker

Baba, bookshelf, calendar/clock, Casio box, sofa and the blank Dadu portrait remain old
placeholders. Curtains are static and lack fabric weave; there is no furnished exterior beyond
the open window. The raw plaster was too dirty and has been deliberately softened. This small
asset set is coherent at the desk but the whole room does not yet meet the realism target.

Highest-priority art work: replace the conspicuous Baba placeholder with a suitable licensed
character, and clean up/author the player idle and foot contacts in a DCC tool before final
character acceptance. Use a lower source-poly mesh with proper hands/face for final characters.
Do not treat generated LODs as completed topology or animation cleanup.

`%APPDATA%/Godot/export_templates` is empty. No standalone EXE is claimed. Exact next step:
with approval for the download, open **Editor → Manage Export Templates → Download and Install**
for **4.6.3 stable**, or install the matching official `.tpz` from that dialog. Then export
the existing **Windows Desktop** preset and playtest the resulting EXE on this laptop.
Installing templates was not attempted. Sources, licences and modifications are recorded in
the root [ASSET_MANIFEST.md](../../ASSET_MANIFEST.md).
