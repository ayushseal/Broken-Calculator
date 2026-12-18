# HOUR_2_PRODUCTION_SUMMARY.md
## Status Audit & Final Handover to Codex (*Hour 2 — Audio & Environment*)

**Session Scope:** Strictly ₹0 research, planning, licensing audit, audio-cue architecture, and initial verified environment staging — **zero existing gameplay scripts, scenes, puzzle systems, or shipped assets were modified**.

---

## 1. Strict Asset Classification (Honesty Matrix)

### A. Verified & Downloaded Assets (On Disk in `assets/staging/environment/`)
Protected by [`.gdignore`](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/assets/staging/.gdignore); validated by [verify_staging.py](file:///C:/Users/Ayush/.gemini/antigravity/brain/20f824ab-e1e0-446e-9d89-b8d2326d11f7/scratch/verify_staging.py) (JSON parse, buffer/image existence, Pillow `verify()`, bounding box measurement) and visually checked via [texture_preview_sheet.png](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/assets/staging/environment/texture_preview_sheet.png):
1. `painted_wooden_sofa` (`1k`, **CC0**, `5,826` tris, `2.452 × 1.281 × 0.787 m`)
2. `wooden_bookshelf_worn` (`1k`, **CC0**, `10,106` tris, `1.374 × 2.063 × 0.581 m`)
3. `wall_clock` (`1k`, **CC0**, `3,658` tris, `0.320 × 0.320 × 0.047 m`)
4. `hanging_picture_frame_01` (`1k`, **CC0**, `2,586` tris, `0.594 × 0.841 × 0.016 m`; confirmed sample insert has NO unrelated real-person face)
5. `cassette_player` (`1k`, **CC0**, `4,830` tris, `0.129 × 0.052 × 0.237 m`)
6. `Television_01` (`1k`, **CC0**, `1,918` tris, `0.600 × 0.457 × 0.471 m`)
7. `cotton_jersey` (`1k`, **CC0**, `Diff`/`Nor_gl`/`ARM` maps — measured **`1024×1025`**, needs 1px crop to `1024×1024`)
8. `fabric_pattern_07` (`1k`, **CC0**, `Col_1`/`Nor_gl`/`ARM` maps — measured `1024×1024` red gingham)

### B. Tested Assets & Systems
- **Tested (Audio Bus Integrity):** Ran Godot `4.6.3` headless check (`.agents/skills/godot-audio/assets/check_audio_buses.gd`) against the existing project → `buses in layout: Master, Music, SFX, Ambience, Voice, UI; unknown bus references: 0`.
- **Tested (File Integrity Only, NOT In-Engine Scene Rendered Yet):** The 8 downloaded Poly Haven packs passed Python glTF/JPG verification on disk; they have **not** been imported or visually rendered inside `living_room.tscn` or `dadu_study.tscn` yet.

### C. Recommended Assets (Ready for Browser Download / Original Authoring)
- **Audio (HTTP 200 Verified Pages — Manual Browser Download Needed):**
  - OpenGameArt CC0 *51 UI sound effects (buttons, switches and clicks)* (`https://opengameart.org/content/51-ui-sound-effects-buttons-switches-and-clicks`) for calculator key clicks & UI ticks.
  - Freesound CC0 *Footsteps on Tiles.wav* (`https://freesound.org/people/RutgerMuller/sounds/50725/`, `24.19 s`) & *Footsteps, Tile, Male Sneakers, Slow Pace.wav* (`https://freesound.org/people/SpliceSound/sounds/170506/`, `22.71 s`) — login required to pull HQ `.wav` and slice into `AudioStreamRandomizer` steps.
  - Kenney CC0 *Interface Sounds*, *Digital Audio*, *Impact Sounds* (`kenney.nl` blocked automated CLI with `HTTP 403`; fetch via normal desktop browser).
- **Environment Catalog Fallbacks (Verified via Poly Haven API — Not Downloaded):** `sofa_02` (`2,728` tris), `ceiling_fan` (`16,356` tris), `side_table_01` (TV stand), `round_spectacles` (Dadu desk prop), `book_encyclopedia_set_01` (`67,306` tris — decimate first).
- **Original Authoring Recommended:** `WallCalendar` Indian `DEC 17` printable sheet PNG, `CasioBox` clean retail box sleeve (`~200` tris, non-infringing packaging), and original microphone voice + DIY cassette foley recordings in Audacity.

### D. Unverified Candidates
- Freesound search candidates whose download pages either timed out over CLI or only appeared via search summaries (`liferecorded_archive` ceiling fan, `stecman` cassette deck, `colorsCrimsonTears` clock, `artemditkovsky` / `aleclubin` room tone, `psubhashish` / `Vrymaa` / `Athul_PR` / `Martin.Sadoux` India ambiences, `MAbdurrahman` calculator click, `Qvantor` glitch, `EverydayEldritch` / `Reitanna` sighs). Must verify live CC0 badge in browser before downloading.

### E. Remaining Blockers
1. **Desktop Tools Not Installed:** Neither `audacity`, `ffmpeg`, nor `blender` is installed yet on this workstation (all free/open-source ₹0 downloads). Needed for slicing tiled footsteps, recording/cleaning Baba & Dadu voice lines, and authoring/decimating custom props (`CasioBox` sleeve, `book_encyclopedia_set_01`).
2. **External Audio Archive Access over CLI:** Automated download of `UI_SFX_Set.zip` timed out and `kenney.nl` / Freesound HQ `.wav` endpoints require interactive browser/login access; therefore zero external `.ogg`/`.wav` files are staged yet (all existing procedural audio remains intact as functional offline fallback).

---

## 2. Final Handover to Codex

### 1. Which Audio Assets Are Ready Now
- `scripts/audio/audio_manager.gd` + `default_bus_layout.tres` (verified `0` unknown buses, Voice-over-Music sidechain ducking intact, procedural `AudioStreamWAV` active for keys, LCD chirp, error buzz, victory chime, cassette click, clock tick, fan hum, calm/exam music).
- Canonical recording checklist for all EN/BN lines ready in [VOICE_RECORDING_PLAN.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/VOICE_RECORDING_PLAN.md).

### 2. Which Assets Were Actually Downloaded
- Strictly the **8 Poly Haven CC0 environment/texture packs** under `assets/staging/environment/` listed in Section 1A above. **Zero external audio files** were downloaded.

### 3. Which Environment Models Are Recommended First
1. `painted_wooden_sofa` (`-4.6, 0.0, 0.6`, matching existing `painted_wooden_chair_02`)
2. `wooden_bookshelf_worn` (`3.8, 0.0, -4.58`, check shelf heights for books/radio)
3. `hanging_picture_frame_01` (`2.2, 1.9, -4.86`, **override `artwork` material slot**!)
4. `wall_clock` (`-2.5, 2.55, -4.85`)
5. `Television_01` (`4.6, ..., 2.8` elevated on a side table)
6. `cassette_player` (Dadu's study workbench / bookshelf)
7. `cotton_jersey` `nor_gl` + `arm` (after 1px crop to `1024×1024`) applied to existing `PleatedCurtain` in `hero_corner.gd`

### 4. Which Sounds Require Original Voice Recording / Audacity Work
- **All spoken Baba EN/BN lines, non-verbal Baba stings (`ahem`, `sigh`, `chuckle`, `watch`), Dadu EN/BN cassette hints (`Chain B` bandpass + `-28 dBFS` hiss), and Heir reaction groans** per [VOICE_RECORDING_PLAN.md](file:///c:/Users/Ayush/.antigravity-ide/Hojoborolo/VOICE_RECORDING_PLAN.md).
- Slicing Freesound CC0 footsteps (`RutgerMuller/50725`, `SpliceSound/170506`) into 6–8 mono `.ogg` files once downloaded in browser.

### 5. Which Assets Require Blender / Image Preparation
- **`cotton_jersey` maps:** Crop `1024×1025` → `1024×1024` (multiple of 4 for BC7 VRAM compression).
- **`CasioBox` retail sleeve & `WallCalendar` artwork:** Needs simple `~200`-tri box mesh in Blender + custom non-infringing packaging / `DEC 17` calendar textures.
- **Optional catalog prop `book_encyclopedia_set_01`:** Requires Blender decimation (`67,306` → `<4,000` tris) before any import.
- **`hanging_picture_frame_01`:** Override Surface 1 (`artwork`) in Godot (or swap texture) so `"Ray Homes"` template text is hidden behind Dadu's blank/sepia placeholder backing.

### 6. Recommended Integration Sequence for Codex
1. **Crop `cotton_jersey` maps** (`1024×1024`) and enhance `PleatedCurtain` material in `scripts/world/hero_corner.gd` (visual-only material upgrade, zero mesh/puzzle risk).
2. **Promote the 6 staged Poly Haven glTF models** cleanly from `assets/staging/environment/` into `assets/environment/`, wire visual meshes while hiding legacy `BoxMesh` shapes **without deleting existing `Interactable` or `CollisionShape3D` nodes**, and update `ASSET_MANIFEST.md`.
3. **Override `hanging_picture_frame_01` inner `artwork` surface** + guard `WallClock/ClockHand` references in `living_room.gd`.
4. **Integrate browser-downloaded CC0 SFX (`UI_SFX_Set`, sliced footsteps)** and **Audacity-cleaned voice `.ogg` clips** into `scripts/audio/audio_manager.gd` using `AudioStreamRandomizer` while keeping `Voice`-to-`Music` sidechain ducking and procedural fallbacks intact.
5. **Run verification gates after every edit:**
   - `python .agents/skills/godot-nodes-scenes/scripts/check_godot_project.py . --json`
   - `godot --headless --path . --script .agents/skills/godot-audio/assets/check_audio_buses.gd`
   - `godot --headless --path . --script .agents/skills/godot-3d-essentials/assets/check_3d_scene.gd -- res://scenes/world/living_room.tscn`
   - `godot --headless --path . --script res://tests/test_runner.gd`
   - Frame capture & FPS verification at `1280×720` on Intel Iris Xe.

### 7. Existing Godot Systems That Must Remain Untouched
- `scripts/puzzle/` (`expression_parser.gd`, `key_mapping_manager.gd`, `puzzle_generator.gd`, `puzzle_validator.gd`, `calculator_engine.gd`, `challenge_manager.gd`)
- `scripts/props/calculator_3d.gd` & `calculator_lcd_display.gd`
- `scripts/player/player_controller.gd` & `scenes/player/player.tscn` camera/collision
- `default_bus_layout.tres` bus names (`Master`, `Music`, `SFX`, `Ambience`, `Voice`, `UI`)
- Already-approved `assets/hero_corner/` (`wooden_table_02`, `brown_floor_tiles`, `painted_plaster_wall`, `painted_wooden_chair_02`) and `-- legacy_visuals` fallback behavior.

### 8. What Remains Incomplete at End of Hour 2
- Browser downloads of Kenney / OpenGameArt / Freesound CC0 audio `.wav`/`.ogg` packs and Audacity recording/mixing sessions.
- Original modeling/texturing of the non-infringing `Casio fx-991CW` prize box sleeve and `WallCalendar` (`DEC 17`) page art.
- Actual promotion/import of the staged `.gltf` models from `assets/staging/` into `living_room.tscn` / `dadu_study.tscn` (waiting for Blender/audio prep + Codex integration pass).
