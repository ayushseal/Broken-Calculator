# PRE_SPRINT_AUDIT.md
## *The Broken Calculator: Dadu's Last Test* — 12-Hour RTX 3050 6GB Production Sprint Readiness Audit

**Audit Date:** 2026-12-18  
**Current Machine Baseline:** Intel i5-1335U, Intel Iris Xe Graphics (driver `32.0.101.7085`), `7.69 GiB` RAM, Windows  
**Target Sprint Workstation:** RTX 3050 `6 GB` laptop/PC (Blender + Audacity + Godot production execution)  
**Mode:** **PREPARATION ONLY** — zero gameplay scripts, scenes, puzzle modules, controllers, cameras, or shipped assets modified.

---

## 1. Current Project Condition

- **Engine & Renderer:** Godot **`4.6.3.stable.official.7d41c59c4`** (`project.godot`), Vulkan **`Forward+`**, Jolt Physics, `1280×720` stretch (`canvas_items`/`expand`), AgX tonemapping (`HeroCorner`).
- **Playable Functional Core (Verified Operational):**
  - 5-stage broken-wiring calculator puzzle campaign (`scripts/puzzle/expression_parser.gd`, `key_mapping_manager.gd`, `puzzle_generator.gd`, `puzzle_validator.gd`, `calculator_engine.gd`, `challenge_manager.gd`).
  - Hero Desk/Window Corner active in `res://scenes/world/living_room.tscn` via `res://scripts/world/hero_corner.gd` (`Wooden Table 02`, `Brown Floor Tiles`, soften-masked `Painted Plaster Wall` + `interior_paint.gdshader`, `Painted Wooden Chair 02`, north window frame/grille, `PleatedCurtain` geometry, layered `DaduNotebook`, warm AgX lighting + `WindowBounceApproximation`). Recoverable to legacy appearance via `-- legacy_visuals`.
  - Temporary protagonist integration: `res://scenes/player/player.tscn` (`VisualMesh` -> `res://scenes/characters/candidate_visual.tscn`, wrapping `res://assets/feasibility/character/man-in-t-shirt-rigged.glb`: `300,000` source tris, 8 LODs down to `1,170`, `24` bones, walk/run only, no facial/finger rig; `walk_speed = 1.6`, `sprint_speed = 3.8`).
  - **Conspicuous Legacy Placeholders Remaining in Runtime Scenes:** `BabaNPC/Visual` (`scenes/characters/baba_character.tscn` stylized block/capsule rig), `Environment/Sofa`, `Environment/Bookshelf`, `Environment/WallClock`, `WallCalendar`, `CasioBox`, `DaduPhoto`, `Environment/VintageTV`, `FamilyChart`, `Environment/CeilingFan`, flat untextured `PleatedCurtain` fabric, plus all primitive boxes in `scenes/world/dadu_study.tscn` (`Workbench`, `CassettePlayer`).
- **Audio Baseline:** `default_bus_layout.tres` (`Master`, `Music`, `SFX`, `Ambience`, `Voice`, `UI`) + `scripts/audio/audio_manager.gd` (`22050 Hz` Mono PCM synthesis + `Voice`-to-`Music` sidechain ducking). **Zero external audio assets integrated yet.**
- **Workstation Software Missing on Current Laptop:** `blender`, `audacity`, and `ffmpeg` are not installed on this machine (expected to be installed/run on the RTX 3050 6GB machine for the 12-hour sprint).

---

## 2. Git & Backup Status

- **Branch & HEAD:** `master` at commit **`6839123`** (`Build playable desk corner and integrate temporary rigged player`).
- **Verified Commit Checkpoints in History:**
  - `6839123` *(HEAD -> master)* — Build playable desk corner and integrate temporary rigged player
  - `21516d1` — Record GPU evidence regression results and realism production plan
  - `d2626a3` — Add isolated licensed character and PBR chair feasibility scene
  - `3a79653` — Checkpoint existing working game before realism feasibility pass
- **Tracked Modified Files (Uncommitted):**
  - `AUDIO_CUE_SHEET.md` (updated additively in Hour 2)
  - `docs/hero_corner/REPORT.md` (updated with Phase II summary & baseline results)
- **Untracked Files (Outside `.gitignore`, Must NOT Be Lost During Transfer):**
  - Root Hour 1 & Hour 2 specification/audit docs (`13` files): `CHARACTER_SHORTLIST.md`, `ZERO_COST_CHARACTER_PIPELINE.md`, `HEIR_CHARACTER_SPEC.md`, `BABA_CHARACTER_SPEC.md`, `FREE_ANIMATION_SHORTLIST.md`, `BLENDER_TO_GODOT_WORKFLOW.md`, `CHARACTER_VERIFICATION_CHECKLIST.md`, `AUDIO_ASSET_SHORTLIST.md`, `ENVIRONMENT_ASSET_SHORTLIST.md`, `VOICE_RECORDING_PLAN.md`, `ENVIRONMENT_INTEGRATION_PLAN.md`, `LICENSES_AND_SOURCES.md`, `HOUR_2_PRODUCTION_SUMMARY.md` (plus `PRE_SPRINT_AUDIT.md`).
  - `assets/staging/` (`45` files, **`12.47 MB`**): `.gdignore` + 8 verified Poly Haven 1K CC0 packs + `texture_preview_sheet.png`.
  - `.agents/` (`259` files, **`1.97 MB`**): installed agent skills (exclude from exported game `.pck`, keep in dev workspace).
- **Git-Ignored Directories (`/.gitignore`):** `.godot/` (`53 MB`, `194` files — regenerates automatically on Godot `--import`), `*.translation`, `build/` (`30.4 MB`, `2` `.pck` files), `export_credentials.cfg`.

### Safe Backup & Transfer Procedure (to RTX 3050 6GB Machine)
1. **Before leaving this laptop:** Commit or bundle cleanly without altering game files:
   - Option A (Recommended Git checkpoint on a dedicated prep branch before transfer):
     - Ensure `git branch -f` / nothing destructive runs; create branch `git checkout -b sprint-prep-2026-12-18`, stage docs + `assets/staging/`, and commit (`git commit -m "Checkpoint Hour 1-2 specs and staged CC0 environment assets"`), while keeping `6839123` intact on `master` as a clean playable tag (`git tag baseline-hero-corner 6839123`).
   - Option B (Zero-Git-history offline USB/archive transfer):
     - Zip the entire project root **excluding `.godot/`** (saves `53 MB`) and optional `build/` (`30.4 MB`) — transfer size of `.git` (`25.36 MB`) + `assets` (`34 MB` incl. staging) + `docs` (`9.18 MB`) + `.agents` (`1.97 MB`) + `scenes`/`scripts`/`tests`/root `.md` is **under `~72 MB` uncompressed**.
2. **On the RTX 3050 machine:** Open in **Godot `4.6.3.stable`**, run `godot --headless --path . --import`, and run `res://tests/test_runner.gd` before making edit #1 of the sprint.

---

## 3. Exact Staged Asset Inventory (`res://assets/staging/environment/`)

Protected by `res://assets/staging/.gdignore` (**`45` files, `13,079,449` bytes / `12.47 MB`**). All Poly Haven **CC0 1.0**:

| Folder (`assets/staging/environment/...`) | Files & Integrity | Measured Tris | Local BBox (`m`) | Texture Formats / Action Required |
|---|---|---:|---|---|
| `painted_wooden_sofa/` | `painted_wooden_sofa_1k.gltf` + `.bin` + `diff`/`nor_gl`/`arm` JPGs | `5,826` | `2.452 × 1.281 × 0.787` | All `1024×1024` JPG (`missing=[]`). Verify backrest scale vs player height |
| `wooden_bookshelf_worn/` | `wooden_bookshelf_worn_1k.gltf` + `.bin` + `diff`/`nor_gl`/`arm` JPGs | `10,106` | `1.374 × 2.063 × 0.581` | All `1024×1024` JPG (`missing=[]`). Ready to promote |
| `wall_clock/` | `wall_clock_1k.gltf` + `.bin` + `diff`/`nor_gl`/`arm`/`glass_arm` JPGs | `3,658` | `0.320 × 0.320 × 0.047` | All `1024×1024` JPG (`missing=[]`). Scale `~1.4–1.6×` for room readability |
| `hanging_picture_frame_01/` | `hanging_picture_frame_01_1k.gltf` + `.bin` + 6 textures (`artwork_*`, frame `*`) | `2,586` | `0.594 × 0.841 × 0.016` | `1024×1024` JPG (`missing=[]`). **Must override `artwork` surface slot** (`Ray Homes` template insert) |
| `cassette_player/` | `cassette_player_1k.gltf` + `.bin` + 6 textures (`body_*`, `tape_*`) | `4,830` | `0.129 × 0.052 × 0.237` | `1024×1024` JPG (`missing=[]`). Scale `~1.25×` on workbench |
| `Television_01/` | `Television_01_1k.gltf` + `.bin` + `diff`/`nor_gl`/`arm` JPGs | `1,918` | `0.600 × 0.457 × 0.471` | `1024×1024` JPG (`missing=[]`). Needs low stand/table underneath |
| `cotton_jersey/` | `textures/cotton_jersey_{diff,nor_gl,arm}_1k.jpg` | — | — | **`1024×1025` JPGs — crop 1px height to `1024×1024` before BC7 import** |
| `fabric_pattern_07/` | `textures/fabric_pattern_07_{col_1,nor_gl,arm}_1k.jpg` | — | — | `1024×1024` JPGs (optional gingham cushion/coaster accent) |
| *(Contact sheet)* | `texture_preview_sheet.png` | — | — | QA sheet (exclude from final runtime `assets/environment/`) |

---

## 4. Environment Integration Checklist (Files & Exact Node Paths)

Target integration strategy: **Non-destructive additive promotion** (move needed packs from `assets/staging/environment/` to `assets/environment/`, wire visual meshes while **keeping every existing `Interactable`, `Area3D`, `CollisionShape3D`, `DaduDesk`, and `CalcFocusCamera` functional**).

- [ ] **Curated Crop & Material Prep:** Crop `cotton_jersey_*_1k.jpg` from `1024×1025` → `1024×1024`; promote approved folders into `assets/environment/` (or `assets/hero_corner/`).
- [ ] **Sofa (`res://scenes/world/living_room.tscn` → `Environment/Sofa` at `(-4.6, 0.23, 0.6)`):**
  - Hide `Environment/Sofa/Seat` and `Environment/Sofa/Back`; child `painted_wooden_sofa_1k.gltf` at local `y = -0.23` (so soles sit at world `y = 0.0`, or adjust parent + `CollisionShape3D` offset cleanly so collision still wraps `2.3 × 0.85 × 0.9` seat).
- [ ] **Bookshelf (`res://scenes/world/living_room.tscn` → `Environment/Bookshelf` at `(3.8, 1.05, -4.65)`):**
  - Hide `Environment/Bookshelf/MeshInstance3D`; align `wooden_bookshelf_worn_1k.gltf` floor-grounded (`y = -1.05` relative to parent, pushed slightly `+Z` so `0.581 m` depth sits flush at `NorthWall` `z = -4.875`). Reposition `Book1..3` & `RadioProp` onto actual shelf board Y planes; preserve `Bookshelf/CollisionShape3D` and `Bookshelf/BookshelfInteractable` (`interaction_id = "bookshelf"`).
- [ ] **Wall Clock (`res://scenes/world/living_room.tscn` → `Environment/WallClock`, X moved to `-2.5` by `scripts/world/hero_corner.gd`):**
  - Hide `Environment/WallClock/ClockFace` and `Environment/WallClock/ClockHand` (do **NOT** delete `ClockHand` unless updating `@onready var clock_hand: Node3D = $Environment/WallClock/ClockHand` in `scripts/world/living_room.gd:8` and `_process` line 113–114!). Mount `wall_clock_1k.gltf` rotated cleanly facing `+Z`.
- [ ] **CRT Television (`res://scenes/world/living_room.tscn` → `Environment/VintageTV` at `(4.6, 0.33, 2.8)`):**
  - Hide `Environment/VintageTV/TVBody`; elevate `Television_01_1k.gltf` on a modest wood stand (`~0.55 m` tall `Side Table` or clean wood table) rotated toward room center `(-135° Y)` while preserving `Environment/VintageTV/TVInteractable` (`interaction_id = "vintage_tv"`).
- [ ] **Curtains (`res://scripts/world/hero_corner.gd` → `curtain(center_x: float)` lines 124–144, nodes named `PleatedCurtain`):**
  - Keep existing procedural `SurfaceTool` geometry (`uv` `0..1`); attach `cotton_jersey_nor_gl_1k.jpg` (`normal_scale = 0.55`) + `cotton_jersey_arm_1k.jpg` (`G -> roughness`, `R -> AO`, `uv1_scale = Vector3(5, 5, 1)`) to `fabric` `StandardMaterial3D`.
- [ ] **Dadu Portrait Frame (`res://scenes/world/living_room.tscn` → `DaduPhoto` at `(-/+)`: X moved to `2.2` by `hero_corner.gd`, `y = 1.85, z = -4.84`):**
  - Hide `DaduPhoto/FrameMesh`; attach `hanging_picture_frame_01_1k.gltf` flush to wall and **override Surface 1 (`artwork`) material** with clean sepia/linen placeholder until final Dadu portrait illustration exists. Preserve `DaduPhoto/Label3D` (optional brass plate) and `DaduPhoto/PhotoInteractable` (`interaction_id = "dadu_photo"`).
- [ ] **Cassette Player (`res://scenes/world/dadu_study.tscn` → `CassettePlayer` at `(-2.0, 0.85, -2.4)`):**
  - Hide `CassettePlayer/MeshInstance3D` (`BoxMesh_cassette`); place `cassette_player_1k.gltf` (`~1.25×` scale, resting flush on `CassettePlayer/SideTable` top at local `y = -0.07`), preserving `CassettePlayer/SideTable`, `Label3D`, and `CassettePlayer/CassetteInteractable` (`interaction_id = "cassette"`).
- [ ] **Still Needs Custom Authoring During Sprint:** Indian `DEC 17` wall calendar PNG (`WallCalendar` at `(-2.5, 1.9, -4.84)`) and safe non-infringing `Casio fx-991CW` retail sleeve mesh (`CasioBox` at `(-2.5, 0.82, -4.2)`).

---

## 5. Blender Character Pipeline Checklist (Strict ₹0)

Reference docs: [ZERO_COST_CHARACTER_PIPELINE.md](ZERO_COST_CHARACTER_PIPELINE.md), [HEIR_CHARACTER_SPEC.md](HEIR_CHARACTER_SPEC.md), [BABA_CHARACTER_SPEC.md](BABA_CHARACTER_SPEC.md), [FREE_ANIMATION_SHORTLIST.md](FREE_ANIMATION_SHORTLIST.md), [BLENDER_TO_GODOT_WORKFLOW.md](BLENDER_TO_GODOT_WORKFLOW.md), [CHARACTER_VERIFICATION_CHECKLIST.md](CHARACTER_VERIFICATION_CHECKLIST.md).

- [ ] **1. Install Required Free Tools on RTX 3050 Machine:**
  - Blender `4.2 LTS` or `4.5 LTS` (GPLv3, `blender.org`) — mandatory minimum `4.2+` for MPFB2 extension platform.
  - Install **MPFB2 (`v2.0.15+`)** via *Edit → Preferences → Get Extensions*.
  - Download & install offline ZIPs from `static.makehumancommunity.org/assets/assetpacks.html`: `makehuman_system_assets` (**CC0**), `faceunits01` (**CC0**, 54 ARKit keys), `visemes01` (**CC0**, 22 Microsoft visemes), `visemes02` (15 VR visemes), `skins02` (**CC0**), `hair01` (**CC0**), `bodyparts05` (**CC0** moustaches), plus audited CC0/CC-BY items from `shirts01`/`03` and `pants01`/`02`.
- [ ] **2. Author *The Heir* (`heir_source.blend`) & *Baba* (`baba_source.blend`):**
  - Phenotype mix (`Asian 0.55–0.65 / Caucasian 0.35–0.45`), Age (`0.22–0.28` Heir / `0.62–0.70` Baba), Height (`~1.73 m` Heir / `~1.69 m` Baba).
  - Attach **`GameEngine`** rig (~53–56 bones with **30 finger bones**); enforce symmetrical **T-Pose** and soles flush at Blender **`Z = 0.0`**.
  - Load **`faceunits01` + `visemes01` (+ `visemes02`)** via *MPFB → Operations → Face operations → Load face shape keys*; test `eyeBlinkLeft`, `browOuterUpRight`, `jawOpen`, `mouthSmileLeft`.
  - Simplify procedural `Enhanced` skin shaders to clean `Principled BSDF` (`1024×1024` `Albedo`, `Roughness`, `Normal`).
  - Run **MPFB → Create Export Copy** with **Bake modeling shapekeys** + **Interpolate facial shape keys** + **Apply Mask Modifiers** + **Delete Helpers**. Verify `14k–22k` LOD0 tris.
- [ ] **3. Export `.glb` (Critical Exporter Flags):**
  - Format: `glTF Binary (.glb)` | `+Y Up`: **ON** | **`Apply Modifiers`: OFF (mandatory!)** | **`Shape Keys`: ON** | `Export Deformation Bones Only`: **ON** | `Skinning`: **ON**.
  - Round-trip inspect exported `.glb` in fresh Blender scene to confirm all 54 ARKit + viseme shape keys survived.
- [ ] **4. Godot `4.6.3` Import & Mixamo Retargeting:**
  - Never auto-rig MPFB2 meshes on Mixamo. Download Mixamo clips on Y Bot/X Bot as **`FBX Binary`, `Without Skin`, `30 FPS`, `Keyframe Reduction: None`**, with **`In Place` ON** for Walk/Run.
  - Configure shared `SkeletonProfileHumanoid` `BoneMap` (`mpfb_gameengine_bonemap.tres` mapping all 30 fingers) on `heir.glb` and `baba.glb`; import Mixamo `.fbx` clips as `AnimationLibrary` `.res` with matching `SkeletonProfileHumanoid` `BoneMap`.
  - Wrap `heir_visual.tscn` inside `scenes/player/player.tscn` preserving `candidate_visual.gd` (`set_locomotion`, `play_reaction`), and `baba_visual.tscn` inside `scenes/characters/baba_character.tscn` preserving `BabaCharacter.play_reaction` (without altering `living_room.gd` reaction state names!).

---

## 6. Audio Integration Checklist (Non-Destructive)

Reference files: [default_bus_layout.tres](default_bus_layout.tres), [scripts/audio/audio_manager.gd](scripts/audio/audio_manager.gd), [AUDIO_CUE_SHEET.md](AUDIO_CUE_SHEET.md), [AUDIO_ASSET_SHORTLIST.md](AUDIO_ASSET_SHORTLIST.md), [VOICE_RECORDING_PLAN.md](VOICE_RECORDING_PLAN.md).

- [ ] **1. Install Audacity `3.x` (GPLv3, `audacityteam.org`)** on RTX 3050 machine.
- [ ] **2. Download Browser-Only CC0 SFX (Free Login / Browser):**
  - `https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks` (CC0 mechanical key clicks & UI).
  - `https://freesound.org/people/RutgerMuller/sounds/50725/` & `https://freesound.org/people/SpliceSound/sounds/170506/` (CC0 tiled footsteps — slice 6–8 mono `.ogg` hits per set).
  - Verify Freesound CC0 ambience candidates (`Ceiling Fan`, `Wall Clock`, `Room Tone`, `Kolkata/Indian Birds & Sparse Traffic`) in browser; remember **never check raw Mixamo/Mixkit/Freesound source zips into public redistribution if license forbids standalone extraction**.
- [ ] **3. Record & Process Canonical EN/BN Dialogue (Offline):**
  - Follow [VOICE_RECORDING_PLAN.md](VOICE_RECORDING_PLAN.md) (`Chain A` Baba + `Chain B` Dadu cassette `220 Hz–5.5 kHz` bandpass + `-28 dBFS` tape hiss, normalized to consistent LUFS/peak `-1.0 dB` so `AudioManager._setup_ducking()` compressor triggers cleanly).
- [ ] **4. Wire Into `AudioManager` (`scripts/audio/audio_manager.gd`) Without Changing Bus Names:**
  - Keep `Master`, `Music` (`-3 dB`), `SFX` (`0 dB`), `Ambience` (`-6 dB`), `Voice` (`0 dB`), `UI` (`0 dB`), and `set_bus_volume()` squared taper intact.
  - Replace/augment `_gen_*` streams incrementally with `AudioStreamRandomizer` (`random_pitch_semitones`, `random_volume_offset_db`, `max_polyphony = 4`) and 3D `AudioStreamPlayer3D` emitters on `CeilingFan`, `WallClock`, `VintageTV`, North Window, and `dadu_study/CassettePlayer`.
  - Add missing cue methods (`play_step`, `play_div_zero`, `play_hint`, `play_tv_static`) and verify `check_audio_buses.gd` returns `0` unknown buses.

---

## 7. Export Blockers (`Windows Desktop` Standalone EXE)

Inspected `export_presets.cfg`, `build/`, and `%APPDATA%\Godot\export_templates`:
1. **Primary Blocker — Empty Export Templates Directory:**
   - `C:\Users\Ayush\AppData\Roaming\Godot\export_templates` exists as an **empty folder** (no `4.6.3.stable` Windows desktop release/debug templates installed; confirmed `custom_template/debug=""` and `custom_template/release=""` in `export_presets.cfg`).
   - Result: `.pck` packing (`build/windows/TheBrokenCalculator.pck`, `31,493,820` bytes) works today, but standalone `build/windows/TheBrokenCalculator.exe` (`binary_format/embed_pck=true`) **cannot be generated until `4.6.3.stable` export templates are installed**.
2. **`export_presets.cfg` Cleanup Recommended Before Shipping:**
   - Current `exclude_filter`: `"tests/*,docs/*,*.md,assets/feasibility/chair/*,scenes/feasibility/*,scripts/feasibility/*"`
   - Recommend also excluding `assets/staging/*` (redundant safeguard alongside `.gdignore`), `.agents/*`, and unused feasibility character assets once final MPFB2 Heir & Baba replace `man-in-t-shirt-rigged.glb` (~13 MB saving in final `.pck`!).
3. **Standalone Playtest Gap:** No packaged Windows EXE smoke run has been executed yet.

---

## 8. Baseline Test Results (Executed Directly, Logs Saved)

All 9 checks were executed directly against the current untouched working tree; logs are persisted under `C:\Users\Ayush\.gemini\antigravity\brain\20f824ab-e1e0-446e-9d89-b8d2326d11f7\scratch\audit_logs\`:

| Check / Script | Command | Exit | Result | Notes / Saved Log |
|---|---|---:|---|---|
| Project static integrity | `python .agents/skills/godot-nodes-scenes/scripts/check_godot_project.py . --json` | `0` | **`112` files, `0` errors, `0` warnings** | `project_check.json` |
| Audio bus layout audit | `godot --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd` | `0` | **`Master, Music, SFX, Ambience, Voice, UI`; `0` unknown buses** | `audio_buses.log` |
| Living Room 3D check | `godot --headless --path . --script .agents/skills/godot-3d-essentials/assets/check_3d_scene.gd -- res://scenes/world/living_room.tscn` | `0` | **`3D scene problems: 0`** (`visible lights: 3`, `HERO_CORNER_READY`, `SCENE_READY`) | `scene_3d_living_room.log` (notes `ObjectDB instances leaked at exit` warning) |
| Dadu's Study 3D check | `godot --headless --path . --script .agents/skills/godot-3d-essentials/assets/check_3d_scene.gd -- res://scenes/world/dadu_study.tscn` | **`1`** | **`3D scene problems: 1` (`ERROR: SouthWall/MeshInstance3D is behind the camera`)** | `scene_3d_dadu_study.log` (spawned player at `(0,0,-0.2)` faces `-Z`, placing enclosed `SouthWall` at `z=4` behind `Camera3D`; benign for an enclosed room, logged without touching scene) |
| Core gameplay & puzzle tests | `godot --headless --path . --script res://tests/test_runner.gd` | `0` | **`457` passed, `0` failed** | `test_runner.log` |
| UI multi-resolution layout | `godot --headless --path . --script res://tests/test_ui_layout.gd` | `0` | **`184` passed, `0` failed** (`1280×720`, `1920×1080`, `1536×648`, `1152×864`) | `test_ui_layout.log` |
| Character animation states | `godot --headless --path . --script res://tests/test_animation_states.gd` | `0` | **`30` passed, `0` failed** | `test_animation_states.log` |
| Imported mesh/rig audit | `godot --headless --path . --script res://tests/test_realism_imports.gd` | `0` | **`16` passed, `0` failed** (audits `man-in-t-shirt-rigged.glb` — update/add Heir/Baba audit in Sprint Hour 6) | `test_realism_imports.log` |
| Living room hero integration | `godot --headless --path . --script res://tests/test_hero_corner.gd` | `0` | **`25` passed, `0` failed** | `test_hero_corner.log` (notes `ObjectDB instances leaked at exit` warning) |

---

## 9. Recommended 12-Hour Execution Order (RTX 3050 6GB Sprint)

- **Hours 0.0–0.5 (Workstation Bootstrap):** Verify transfer on RTX 3050 machine (`git status`, `test_runner.gd`), install **Blender `4.2 LTS` / `4.5 LTS`**, **MPFB2 + CC0 packs**, **Audacity `3.x`**, and **Godot `4.6.3` Windows Export Templates**.
- **Hours 0.5–3.0 (Environment Pass — Fast Visual Win):** Crop `cotton_jersey` (`1024×1024`), promote the 6 staged Poly Haven glTF models into `assets/environment/`, wire Sofa / Bookshelf / Clock / CRT TV / Dadu Frame (`artwork` override) / Study Cassette Player / Curtain weave cleanly without touching puzzles, author simple `Casio fx-991CW` sleeve box + `WallCalendar` `DEC 17` PNG, and run `test_hero_corner.gd` + `720p` GPU frame capture.
- **Hours 3.0–6.5 (Hero Characters in Blender MPFB2):** Author *The Heir* and *Baba* (`GameEngine` 30-finger rig + `faceunits01` + `visemes01`), convert skin shaders to `Principled BSDF`, run `Create Export Copy`, export `.glb` (`Apply Modifiers` OFF, `Shape Keys` ON), and verify Blend Shapes + `SkeletonProfileHumanoid` retargeting with Mixamo Y-Bot `.fbx` clips in an isolated test scene before replacing `VisualMesh` & `BabaNPC/Visual`.
- **Hours 6.5–9.0 (Character Integration & Cinematics):** Swap `heir_visual.tscn` and `baba_visual.tscn` behind existing `candidate_visual.gd` / `BabaCharacter` APIs, wire lip-flap/eyebrow/facepalm Blend Shape tweens, polish opening cinematic & Casio handover framing (`opening_cinematic.gd`), and re-verify foot contacts + `test_hero_corner.gd`.
- **Hours 9.0–11.0 (Audio & Voice Production):** Download browser CC0 SFX (`UI_SFX_Set`, footsteps, verified ambience), record & Audacity-clean EN/BN Baba + Dadu cassette voice lines, wire `AudioStreamRandomizer` + 3D spatial emitters into `audio_manager.gd`, verify `check_audio_buses.gd` + `Voice`-to-`Music` ducking loudness balance.
- **Hours 11.0–12.0 (QA, Standalone EXE Export & Final Playtest):** Update `ASSET_MANIFEST.md` & `export_presets.cfg`, run all headless suites + `1280×720` / `1920×1080` GPU verification, export standalone `build/windows/TheBrokenCalculator.exe`, and execute a full human end-to-end playthrough (Stages 1–5 + Dadu Study + Finale).

---

## 10. Risks & Fallback Procedures

| Risk | Likelihood / Impact | Mitigation & Exact Fallback |
|---|---|---|
| **Mixamo-to-MPFB2 twist/shoulder collapse** | Medium / High | Enforce strict T-Pose in MPFB2 before `.glb` export + use Godot `SkeletonProfileHumanoid` `Rest Fixer` (`Apply Node Transforms`). Fallback: keep `candidate_visual.gd` walk/run wrapper temporarily on `heir` while prioritizing Baba replacement first. |
| **`Apply Modifiers` accidentally enabled on glTF export strips facial shape keys** | High if missed / High | Follow Stage 3 check in `CHARACTER_VERIFICATION_CHECKLIST.md`: re-open exported `.glb` in blank Blender scene immediately and confirm 54 ARKit + visemes appear before closing Blender. |
| **`ClockHand` / `NoteMesh` / `Seat` hidden node causes null `@onready` or physics bug** | Medium / Medium | **Hide** legacy `MeshInstance3D` nodes (`visible = false`) rather than deleting them; retain existing `CollisionShape3D`, `Interactable`, and `@onready var clock_hand` targets (`living_room.gd:8`). |
| **Voice recording / browser SFX delays exceed Hour 9–11 slot** | Medium / Medium | Keep existing procedural PCM fallback in `audio_manager.gd` active (`_gen_key_click`, `_gen_error_buzz`, `_gen_victory_chime`, `_gen_fan_hum`) so the game ships 100% playable offline audio while prioritizing Dadu Cassette + Baba `ahem`/`sigh` first. |
| **`man-in-t-shirt-rigged.glb` `test_realism_imports.gd` fails if deleted prematurely** | Low / Low | Update `test_realism_imports.gd` intentionally only when promoting the final MPFB2 Heir/Baba `.glb`s, or leave feasibility reference excluded cleanly in export filters. |
| **Standalone EXE blocked on target machine too** | Low / High | Install official Godot `4.6.3.stable` export templates immediately in Hour 0 (`Editor → Manage Export Templates`) so Hour 11–12 has zero download surprises. |
