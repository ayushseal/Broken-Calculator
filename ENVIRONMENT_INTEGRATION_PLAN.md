# ENVIRONMENT_INTEGRATION_PLAN.md
## Scene Upgrade Blueprint for Codex (*Living Room* & *Dadu's Study*)

**Core Rule:** Integrate additively (following the `hero_corner.gd` reversible overlay pattern or clean modular sub-scenes) while preserving **all existing `Interactable` areas, `Area3D` collision layers (`collision_layer = 4`), `DaduDesk/Calculator3D` transforms, `CalcFocusCamera`, `ChallengeManager`, `KeyMappingManager`, `ExpressionParser`, and `player.tscn` navigation clearances**.

---

## 1. Staging Location & Godot Import Rule

- All 8 newly downloaded Poly Haven 1K CC0 packs currently live safely inside `res://assets/staging/environment/` (protected by `res://assets/staging/.gdignore` so they **do not** modify active gameplay or inflate the export `.pck`).
- When Codex promotes an asset to production:
  1. Move only approved folders from `assets/staging/environment/<id>/` to `assets/environment/<id>/` (keeping `LICENSE.txt` or Poly Haven record updated in `ASSET_MANIFEST.md`).
  2. Never touch `assets/hero_corner/*` (`wooden_table_02`, `brown_floor_tiles`, `painted_plaster_wall`) or `assets/feasibility/painted_chair/`.

---

## 2. Node-by-Node Replacement & Dressing Map (`scenes/world/living_room.tscn` + `hero_corner.gd`)

| Target Node in `living_room.tscn` | Current Placeholder | Staged / Target Replacement | Transform, Scale & Orientation Guidance | Collision & Interaction Preserved | Performance / Prep Notes |
|---|---|---|---|---|---|
| `Environment/Sofa` | `BoxMesh_sofa_base` + `BoxMesh_sofa_back` at `(-4.6, 0.23, 0.6)`, `rotY = 90°` (`2.3 × 0.85 × 0.9 m`) | `painted_wooden_sofa_1k.gltf` (`5,826` tris; `2.452 × 1.281 × 0.787 m`) | Place floor-grounded at `y = 0.0` (instead of `0.23` centered!), `x = -4.6, z = 0.6`, `rotY = 90°`. Inspect backrest height in Godot (`1.281 m`); gently apply warm cream/ochre diffuse tint or adjust scale `(0.94, 0.78, 1.0)` if tall relative to player eye line (`~1.55 m`). | Hide `Seat` & `Back` meshes; keep `Environment/Sofa/CollisionShape3D` (resize `BoxShape3D` cleanly if needed so player doesn't snag on armrests). | Adds `~5.8k` tris (`3` `1024×1024` textures, `1` GLTF). Matches `painted_wooden_chair_02` aesthetic family. |
| `Environment/Bookshelf` | `BoxMesh_bookshelf` at `(3.8, 1.05, -4.65)` (`1.4 × 2.1 × 0.42 m`) | `wooden_bookshelf_worn_1k.gltf` (`10,106` tris; `1.374 × 2.063 × 0.581 m`) | Ground at `y = 0.0` (existing node sits at `y = 1.05` because `BoxMesh` origin is center; align replacement at `y = 0.0`, `x = 3.8, z = -4.65`), push flush near North Wall (`z = -4.58` given `0.581 m` depth). Keep/adjust `Book1..3` & radio props onto exact shelf board Y heights (`inspect in Godot`). | Hide `MeshInstance3D` box; keep `Bookshelf/CollisionShape3D` & `BookshelfInteractable` (`"bookshelf"` dialogue intact!). | Needs shelf Y-plane check in editor before parenting books/radio/small props so nothing floats. |
| `Environment/WallClock` | `CylinderMesh_clock` + `BoxMesh_clock_hand`, moved by `hero_corner.gd` to `x = -2.5, y = 2.55, z = -4.84` | `wall_clock_1k.gltf` (`3,658` tris; `0.320 × 0.320 × 0.047 m`) | Scale `~1.4–1.6×` if needed for living-room readability from camera distance; flush against North Wall (`z = -4.85`). | Hide `ClockFace` & `ClockHand` primitives (`living_room.gd` references `$Environment/WallClock/ClockHand` if animated — keep/rotate root `WallClock` or guard child hand safely!). | **Verify `living_room.gd` clock-hand rotation script** before hiding `ClockHand`! |
| `WallCalendar` | `BoxMesh_chart` + `"DEC 17 EXAM DAY"` `Label3D` at `(-2.5, 1.9, -4.84)` | Original slim wall-calendar board (`BoxMesh` `0.42 × 0.58 × 0.015 m`) + wire hanger + crisp `1024×1024` Indian calendar page PNG (`Dec 17` circled in red ink) | Keep at `x = -2.5, y = 1.82, z = -4.85` directly below `WallClock` (check zero Z overlap with `CasioBox` shelf!). | Preserve `CalendarInteractable` (`"wall_calendar"`). | Original PNG generated offline; guarantees clean Bengali/Indian wall-calendar legibility. |
| `DaduPhoto` | `BoxMesh_note` scaled on wall + `"DADU"` `Label3D` moved to `x = 2.2, y = 1.85, z = -4.84` | `hanging_picture_frame_01_1k.gltf` (`2,586` tris; `0.594 × 0.841 × 0.016 m`) | Flush on North Wall at `(2.2, 1.9, -4.86)`, scale `~0.85` so frame + `FamilyChart` at `x = 3.1` have clean breathing room. **Override inner `artwork` surface material** with warm matte sepia/cream placeholder backing + keep subtle `"DADU"` brass nameplate until final Dadu portrait illustration is approved! | Preserve `PhotoInteractable` (`"dadu_photo"`). | **CRITICAL:** Inner `Ray Homes` sample insert must be overridden in Godot so placeholder text does not show in gameplay. |
| `CasioBox` | `ShelfMesh` + blue `BoxMesh_casio_box` + `Label3D` at `(-2.5, 0.82, -4.2)` | Author a clean `0.28 × 0.07 × 0.20 m` folded retail-box `.glb` + custom non-infringing scientific-calculator packaging texture (`fx-991CW` blue/white theme), resting on an actual wooden wall console / `wooden_bookshelf` / small table rather than floating slab `ShelfMesh` | Place flush on shelf surface (`y_min = 0.0`), readable during opening cinematic & inspection! *(Do NOT use Poly Haven `cardboard_box_01` shipping box here).* | Preserve `CasioBox/CasioInteractable` (`"casio_box"`). | Pending Blender box sleeve authoring (`~200` tris). |
| `PleatedCurtain` (`hero_corner.gd`) | Static solid color `Color(0.61, 0.39, 0.16)`, `roughness = 0.96`, `SurfaceTool` UVs `(0..1)` | Apply **`cotton_jersey_nor_gl_1k.jpg`** (`normal_scale = 0.55`) + **`cotton_jersey_arm_1k.jpg`** (`G -> roughness`, `R -> AO`) onto the existing `StandardMaterial3D` (`uv1_scale = Vector3(5, 5, 1)`) | **Keep `hero_corner.gd` `SurfaceTool` pleated geometry 100% intact.** Crop `cotton_jersey` maps from `1024×1025` to `1024×1024` before moving from staging so Godot BC7 VRAM compression stays aligned on 4×4 blocks! | Zero collision changes. | Adds woven cotton micro-texture under warm afternoon sunlight with zero geometry cost. |
| `Environment/VintageTV` | Grey `BoxMesh_tv` at `(4.6, 0.33, 2.8)` | `Television_01_1k.gltf` (`1,918` tris; `0.600 × 0.457 × 0.471 m`) + wooden TV stand (`Side Table 01` or modest wood cabinet ~`0.55 m` tall) | Rotate screen facing room center `(-135° Y)` on a low wood cabinet so CRT screen is clearly visible from exploration camera! Attach brief CRT static `AudioStreamPlayer3D`. | Preserve `TVInteractable` (`"vintage_tv"`). | Light (`1.9k` tris); huge atmosphere gain for cricket gag. |
| `CassettePlayer` (`dadu_study.tscn`) & bookshelf deck | Primitive study prop (`dadu_study.tscn`) | `cassette_player_1k.gltf` (`4,830` tris; `0.129 × 0.052 × 0.237 m`) | Scale `1.25×` on workbench in `dadu_study.tscn` (`y = workbench top`); attach `AudioStreamPlayer3D` for Dadu's cassette recordings & mechanical clicks. | Preserve `CassettePlayer/CassetteInteractable`. | Ready in staging (`1k` textures including orange/blue cassette tape!). |
| **Tablecloth / Cushion Accent (Optional)** | None | `fabric_pattern_07` (`1024×1024` gingham `col_1`/`nor_gl`/`arm`) | Use sparingly ONLY as a small coaster cloth under radio/tea tray or single cushion accent—do **NOT** put checkered cloth on the hero desk (keep `wooden_table_02` grain clean under calculator!). | None. | Prevents room clutter while reinforcing nostalgic domestic feel. |

---

## 3. Estimated Added Render Cost (Intel Iris Xe / `1280×720`)

| Item | Added LOD0 Tris | `1024×1024` Maps | Est. VRAM (`VRAM Compressed` BC7/RGTC) |
|---|---:|---:|---:|
| `painted_wooden_sofa` | `5,826` | 3 | `~2.5 MiB` |
| `wooden_bookshelf_worn` | `10,106` | 3 | `~2.5 MiB` |
| `wall_clock` | `3,658` | 4 | `~3.0 MiB` |
| `hanging_picture_frame_01` | `2,586` | 6 | `~4.0 MiB` |
| `Television_01` | `1,918` | 3 | `~2.5 MiB` |
| `cassette_player` (study / shelf) | `4,830` | 6 | `~4.0 MiB` |
| `cotton_jersey` curtain maps | `0` (existing mesh) | 3 (`2` active if using albedo color + `nor_gl`/`arm`) | `~1.5 MiB` |
| **Total Living Room Net Addition** | **`~24,094` tris** (with Godot auto-LODs enabled) | `~22` maps | **`~16–20 MiB`** |

*Baseline comparison (`docs/hero_corner/REPORT.md`):* Existing room uses `228–237 MiB` video memory (`482` draw calls). Adding `~24k` LOD0 triangles (`~6–8` draw calls) and `~16–20 MiB` VRAM keeps the living room well inside the **60 FPS VSync** budget on Intel Iris Xe.
