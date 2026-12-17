# VISUAL AUDIT — PHASE II BASELINE

**Date:** 2026-12-17  
**Engine & Renderer:** Godot 4.6.3-stable (`Forward+`, Intel Iris Xe Graphics)  
**Baseline Captures:** `01_living_room_overview.png` through `05_dadu_study.png` (captured directly from live Godot Vulkan viewport at `1280x720`).

---

## 1. Tooling & Pipeline Verification
- **Godot:** `4.6.3.stable.official.7d41c59c4` (installed and verified; supports `Forward+`, `Compatibility`, headless tests, and live PNG capture).
- **Blender:** **NOT INSTALLED** on this machine (`blender` not found on PATH or standard Windows directories).
- **Audacity / FFmpeg / ImageMagick / GIMP:** **NOT INSTALLED**.
- **Available Art Tools:** `image-generator` (concept reference sheets), Python 3.14.6 + Pillow 12.3.0 (procedural texture/mask generation & raster QA), Godot 4 procedural/modular 3D meshes (`ArrayMesh` / beveled primitives / `StandardMaterial3D` / `.gdshader`).
- **Baseline Regression Status:**
  - `check_godot_project.py`: 43 files, 0 errors, 0 warnings.
  - `tests/test_runner.gd`: 443 passed, 0 failed.
  - `tests/test_ui_layout.gd`: 128 passed, 0 failed.
  - `check_audio_buses.gd`: 0 unknown buses.

---

## 2. Visual Critique of Baseline Build

| Area | Current State | Weaknesses Identified in Screenshots | Priority |
|---|---|---|---|
| **The Calculator (Hero Asset)** | Single sharp `BoxMesh` slab with flat `Label3D` text and 19 flat box keys | 1. No vintage silhouette (no angled display wedge, recessed LCD bezel, solar strip, or casing trim).<br>2. Top row `(`, `)`, `⌫` sits too close to the LCD screen.<br>3. No pixel-art facial expressions (only `LOL (0)` text), no scuff/wear texture, no electrical glitch shader.<br>4. Bottom HUD prompt overlaps the bottom edge of the calculator casing. | **P0 — Immediate Milestone** |
| **Characters (Heir & Baba)** | Plain `CapsuleMesh` placeholders with a floating box nose and `"BABA"` text label | Expressive cartoon proportions, faces, clothing (kurta/shirt, glasses, moustache), and animation state machines are absent. Blocked on Blender or articulated procedural character rigs. | **P1 — Next Milestone** |
| **Living Room Environment** | Box room with flat walnut floor, mustard sofa block, brown monolith bookshelf, floating `CasioBox` | 1. `CasioBox` shelf mesh is offset underground, leaving the Casio box floating in mid-air.<br>2. `Bookshelf` has no shelves/books; `CeilingFan` lacks motor hub/downrod; `DaduPhoto` is an unframed slab.<br>3. `SunWindow` has no sill/shutters or light shaft volume. | **P2 — Environment Pass** |
| **Dadu's Study** | Single green back wall, brown slab workbench, floating `Cassette Player` | Missing East/West walls and ceiling; `Cassette Player` floats without a table; player spawns inside the `ReturnDoor` trigger (`[E] Return to Living Room` visible immediately). | **P2 — Environment Pass** |
| **Final Exam & Ending UI** | `ExamSpotlight` highlights the desk; `EndingPanel` is a semi-transparent dark box centered over the keypad | Ending panel visually collides with the calculator behind it; needs cleaner certificate framing and final comedy beat. | **P2 — UI/Finale Pass** |

---

## 3. Immediate Production Plan (Phase II — Milestone 1)
Per Section 15, this iteration focuses exclusively on:
1. Generating visual reference sheets (`docs/concept/`) and updating `ASSET_MANIFEST.md`.
2. Building the **production-quality Hero Calculator** (`calculator_3d.tscn` + `calculator_3d.gd` + `lcd_display.gdshader` + `worn_plastic.gdshader` / procedural wear textures):
   - Two-tone stepped vintage casing with angled upper display wedge, side grip ribs, recessed dark LCD bezel, solar cell strip with grid lines, metallic `"DADU-84"` nameplate, rubber feet, and clear keypad spacing.
   - Beveled/stepped keycaps with crisp legends (`C`, `=`, `⌫` distinct silhouettes).
   - **Dynamic Pixel-Art LCD Face (`SubViewport` / procedural pixel-grid shader or `TextureRect` pixel canvas)** showing expressive animated faces: **Smug**, **Confused**, **Angry/Glitch**, **Idle Blink**, and **Victorious/Grudging**, plus controlled horizontal scanline/glitch distortion on errors (respecting `reduce_shake`).
   - Improved `CalcFocusCamera` framing so the HUD prompt never overlaps the calculator body.
3. Validating with regression tests and fresh in-game screenshots, then **stopping for visual approval** before character/environment production.
