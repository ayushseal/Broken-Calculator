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

## Phase II Advancements — Zero-Cost Character Pipeline, Audio Blueprint & Environment Staging (2026-12-18)

No gameplay scripts, scenes, puzzle modules, or shipped runtime assets have been altered since commit `6839123`; all advancements below sit in root documentation and an isolated staging directory (`assets/staging/.gdignore`) ready for Phase III integration under a **strictly ₹0 budget**.

### 1. ₹0 Character Production Pipeline & Specs (Not Yet Built in Blender)
Replaced earlier commercial character recommendations ([CHARACTER_SHORTLIST.md](../../CHARACTER_SHORTLIST.md)) with a strictly free pipeline:
- **Pipeline & Workflow:** [ZERO_COST_CHARACTER_PIPELINE.md](../../ZERO_COST_CHARACTER_PIPELINE.md), [BLENDER_TO_GODOT_WORKFLOW.md](../../BLENDER_TO_GODOT_WORKFLOW.md), and [CHARACTER_VERIFICATION_CHECKLIST.md](../../CHARACTER_VERIFICATION_CHECKLIST.md) specify **MakeHuman + MPFB2 (`v2.0.15+`)** inside Blender (`4.2 LTS+`), retaining the **MPFB2 `GameEngine` rig** (`~53–56` bones, `30` articulated finger bones per character), **CC0 `faceunits01` (54 ARKit shape keys)**, and **CC0 `visemes01` / `visemes02`** (`22` / `15` speech visemes).
- **Retargeting & Offline Preservation:** Mixamo free clips ([FREE_ANIMATION_SHORTLIST.md](../../FREE_ANIMATION_SHORTLIST.md); `FBX Binary`, `Without Skin`, `30 FPS`, `In Place`) are retargeted onto the retained MPFB2 skeleton inside Godot `4.6.3` via `SkeletonProfileHumanoid` + `BoneMap` (preserving facial blend shapes and avoiding Meshy Free's 10/month untextured `Meshy 6 Lite` download cap under CC BY 4.0).
- **Character Sheets:** [HEIR_CHARACTER_SPEC.md](../../HEIR_CHARACTER_SPEC.md) (`14k–20k` LOD0 tris target, South Asian proportions, preserves `candidate_visual.gd` locomotion/reaction hooks) and [BABA_CHARACTER_SPEC.md](../../BABA_CHARACTER_SPEC.md) (`15k–22k` LOD0 tris target, mature build, CC0 moustache, wrist-watch prop, EN/BN viseme lip-sync & facial comedy states).

### 2. Audio Identity, Cue Sheet & Voice Plan (Not Yet Recorded / Downloaded)
- **Additive Audio Blueprint:** [AUDIO_CUE_SHEET.md](../../AUDIO_CUE_SHEET.md) preserves `default_bus_layout.tres` (`Master`, `Music`, `SFX`, `Ambience`, `Voice`, `UI`) and `AudioManager` Voice-over-Music sidechain ducking while adding 3D spatial/2D cue routing for ceiling fan hum, indoor room tone, exterior Kolkata window birds/traffic, `AudioStreamRandomizer` tile footsteps, mechanical/piezo/glitch calculator feedback, Dadu cassette transport, and Baba reactions.
- **Voice & Foley Sources:** [VOICE_RECORDING_PLAN.md](../../VOICE_RECORDING_PLAN.md) covers offline Audacity EQ/NR/compression + analog cassette coloration across existing EN/BN lines (`dialogue_catalogue.gd`, `comedy_director.gd`, `dadu_study.gd`). [AUDIO_ASSET_SHORTLIST.md](../../AUDIO_ASSET_SHORTLIST.md) and [LICENSES_AND_SOURCES.md](../../LICENSES_AND_SOURCES.md) log verified `CC0` web pages (OpenGameArt *51 UI SFX*, Freesound *Footsteps on Tiles* `50725` and `170506`, Kenney audio) requiring browser/login download; **zero external audio files are staged yet**.

### 3. Downloaded & Verified Staging Environment Assets (`assets/staging/environment/`)
Protected from Godot's runtime `.pck` by `.gdignore`; verified locally for valid glTF JSON, intact `.bin`/image links, measured bounds, `1024×1024` JPG integrity, and inspected visually via [texture_preview_sheet.png](../../assets/staging/environment/texture_preview_sheet.png) (all Poly Haven **CC0 1.0**, **not yet imported or rendered in `living_room.tscn` / `dadu_study.tscn`**):

| Asset ID | Role | Tris (measured `.gltf`) | Local Size (`m`) | Integration Notes ([ENVIRONMENT_INTEGRATION_PLAN.md](../../ENVIRONMENT_INTEGRATION_PLAN.md)) |
|---|---|---:|---|---|
| `painted_wooden_sofa` | Living-room `Sofa` | `5,826` | `2.452 × 1.281 × 0.787` | Matches `painted_wooden_chair_02`; check backrest height & floor grounding (`y = 0`) |
| `wooden_bookshelf_worn` | Living-room `Bookshelf` | `10,106` | `1.374 × 2.063 × 0.581` | Fits `(1.4 × 2.1 × 0.42)` slot; align shelf Y heights for books & radio |
| `wall_clock` | Living-room `WallClock` | `3,658` | `0.320 × 0.320 × 0.047` | Guard `$Environment/WallClock/ClockHand` references before hiding cylinder placeholder |
| `hanging_picture_frame_01` | `DaduPhoto` frame | `2,586` | `0.594 × 0.841 × 0.016` | Override Surface 1 (`artwork`) in Godot so sample text is replaced by blank sepia backing |
| `Television_01` | Living-room `VintageTV` | `1,918` | `0.600 × 0.457 × 0.471` | Place atop a low wooden stand/side table |
| `cassette_player` | `CassettePlayer` (`dadu_study`) | `4,830` | `0.129 × 0.052 × 0.237` | Scale `~1.25×` cleanly onto study workbench |
| `cotton_jersey` | Curtain weave `nor_gl` / `arm` | — | `1024×1025` maps | Crop 1px height to `1024×1024` for BC7 compression before applying to `PleatedCurtain` |
| `fabric_pattern_07` | Optional gingham cloth accent | — | `1024×1024` maps | Keep for small side coaster/cushion accent only (exclude from hero desk) |

Full environment comparison & remaining custom items (Indian `DEC 17` calendar, safe non-infringing `Casio fx-991CW` sleeve box): [ENVIRONMENT_ASSET_SHORTLIST.md](../../ENVIRONMENT_ASSET_SHORTLIST.md) and [HOUR_2_PRODUCTION_SUMMARY.md](../../HOUR_2_PRODUCTION_SUMMARY.md).

### Latest Verified Regression Checks (Post-Update Baseline)
- `python .agents/skills/godot-nodes-scenes/scripts/check_godot_project.py . --json`: `112` files checked, `0` errors, `0` warnings.
- `check_audio_buses.gd` (headless): `Master, Music, SFX, Ambience, Voice, UI` verified; `0` unknown bus references.
- `res://tests/test_runner.gd` (headless): **`457` passed, `0` failed**.

## Remaining work and delivery blocker

Baba, sofa, bookshelf, calendar, clock, Casio box, Dadu portrait artwork, CRT TV, and Dadu study cassette deck replacements remain **unintegrated in `living_room.tscn` / `dadu_study.tscn`** (staged Poly Haven `.gltf` models still need scene promotion, `artwork` surface override, and `cotton_jersey` 1px crop). `PleatedCurtain` in `hero_corner.gd` still uses flat untextured mustard until `cotton_jersey` maps are wired; there is no furnished exterior beyond the open window. The temporary player candidate (`man-in-t-shirt-rigged.glb`) remains active until the MPFB2 Heir & Baba rigs are authored.

**Workstation tool & audio gaps:** `blender`, `audacity`, and `ffmpeg` are not installed on this workstation (all ₹0 open-source installs needed before MPFB2 character authoring, box-sleeve modeling, `book_encyclopedia_set_01` decimation, and EN/BN voice recording/cassette mixing). OpenGameArt / Kenney / Freesound CC0 `.ogg`/`.wav` packs still need manual browser downloads before wiring into `audio_manager.gd`.

**Standalone export blocker:** `%APPDATA%/Godot/export_templates` is empty, so no standalone EXE is claimed. Exact next step: with approval for the download, open **Editor → Manage Export Templates → Download and Install** for **4.6.3 stable**, or install the matching official `.tpz` from that dialog. Then export the existing **Windows Desktop** preset and playtest the resulting EXE on this laptop. Installing templates was not attempted. Sources, licences and modifications are recorded in the root [ASSET_MANIFEST.md](../../ASSET_MANIFEST.md) and [LICENSES_AND_SOURCES.md](../../LICENSES_AND_SOURCES.md).
